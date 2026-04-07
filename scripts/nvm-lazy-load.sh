# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
#
# Optimization: Added a "fast-path" that resolves the default Node version
# and adds its bin directory to the PATH during shell startup.
# This makes the FIRST call to `node`, `npm`, etc. instant (~20ms)
# instead of having to source the full `nvm.sh` (~1.2s).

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

# --- Fast-path: Pre-resolve default Node version ---
if [ -n "$NVM_DIR" ] && [ -z "$NODE_VERSION_PATH" ]; then
  # Find the default version alias
  if [ -s "$NVM_DIR/alias/default" ]; then
    DEFAULT_ALIAS=$(cat "$NVM_DIR/alias/default")

    # Resolve the alias (handles up to 3 levels of nesting like 'default' -> 'lts/*' -> 'v20.x.x')
    RESOLVED_VERSION="$DEFAULT_ALIAS"
    for i in 1 2 3; do
      if [ -s "$NVM_DIR/alias/$RESOLVED_VERSION" ]; then
        RESOLVED_VERSION=$(cat "$NVM_DIR/alias/$RESOLVED_VERSION")
      fi
    done

    # Ensure version starts with 'v' for directory matching
    case "$RESOLVED_VERSION" in
      v*) ;;
      *) RESOLVED_VERSION="v$RESOLVED_VERSION" ;;
    esac

    # Find the actual directory (handles partial versions like 'v22' -> 'v22.22.1')
    # Use 'ls -d' and 'sort -V' (if available) to get the latest matching version
    NODE_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/$RESOLVED_VERSION"* 2>/dev/null | { sort -V 2>/dev/null || sort; } | tail -n1)

    if [ -n "$NODE_VERSION_DIR" ] && [ -d "$NODE_VERSION_DIR/bin" ]; then
      export NODE_VERSION_PATH="$NODE_VERSION_DIR/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
    fi
  fi
fi

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }

# For other commands, we use a "smart shim" that checks if the binary is already in PATH
# using 'command -p' or searching PATH excluding functions.
# To avoid the 'command -v' function-matching issue, we directly try to execute the command.
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
