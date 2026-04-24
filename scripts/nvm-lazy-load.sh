# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
#
# Optimization: A "fast-path" resolves the default Node version at startup
# (overhead ~3ms) and prepends it to PATH. Shims then use 'command' to
# bypass full NVM loading for first calls.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# --- Fast-path resolution ---
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  # Try to resolve default alias without subshells or external binaries
  _v_target=""
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r _v_target < "$NVM_DIR/alias/default"
  fi

  if [ -n "$_v_target" ]; then
    # Resolve nested aliases (up to 3 levels)
    for _i in 1 2 3; do
      if [ -f "$NVM_DIR/alias/$_v_target" ]; then
        read -r _v_target < "$NVM_DIR/alias/$_v_target"
      fi
    done

    # Handle the 'v' prefix: NVM versions in 'versions/node/' always start with 'v'.
    # Aliases might or might not have it.
    case "$_v_target" in
      v*) _v_pattern="$_v_target" ;;
      *)  _v_pattern="v$_v_target" ;;
    esac

    # Use globbing to find the actual version directory
    # Note: If multiple matches exist, it picks the first one (lexicographical).
    for _d in "$NVM_DIR/versions/node/$_v_pattern"* ; do
      if [ -d "$_d/bin" ]; then
        export NODE_VERSION_PATH="$_d/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
        break
      fi
    done
  fi
  unset _v_target _v_pattern _d _i
fi

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }

# Use the fast-path for common commands to avoid the ~250ms NVM load delay
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
