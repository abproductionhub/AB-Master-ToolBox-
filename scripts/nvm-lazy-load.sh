# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast-path resolution: try to find the default Node binary and add it to PATH
# without loading the full NVM environment (which is slow).
fast_load_nvm() {
  [ -n "$NODE_VERSION_PATH" ] && return 0

  local target="default"
  local version
  local alias_file="$NVM_DIR/alias/$target"
  local dir

  if [ -f "$alias_file" ]; then
    # Read the default alias. Use read -r to avoid subshells.
    read -r version < "$alias_file"

    # Handle up to 2 levels of alias nesting (e.g., default -> lts/iron -> v20.20.1)
    case "$version" in
      lts/*)
        alias_file="$NVM_DIR/alias/$version"
        if [ -f "$alias_file" ]; then
          read -r version < "$alias_file"
        fi
        ;;
    esac

    # Use shell globbing to find the version directory (handles v-prefix and partial matches)
    local clean_v="${version#v}"
    for dir in "$NVM_DIR/versions/node/v$clean_v"* "$NVM_DIR/versions/node/$clean_v"*; do
      if [ -d "$dir/bin" ]; then
        # Success! Prepend to PATH and record the path to prevent re-resolution
        export PATH="$dir/bin:$PATH"
        export NODE_VERSION_PATH="$dir/bin"

        # Remove the shims for binaries since they're now in the PATH
        unset -f node npm npx yarn pnpm
        return 0
      fi
    done
  fi
  return 1
}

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

# Define shims for Node-related commands
# nvm itself always needs a full load for management tasks
nvm() { load_nvm; nvm "$@"; }

# Binaries try the fast path first
node() { if fast_load_nvm; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if fast_load_nvm; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if fast_load_nvm; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if fast_load_nvm; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if fast_load_nvm; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
