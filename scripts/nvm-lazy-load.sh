# ⚡ Bolt: Fast-path NVM loading
# This script optimizes shell startup by directly injecting the default Node version's
# bin directory into PATH, avoiding the overhead of loading the full NVM environment
# until needed.

load_nvm() {
  # Remove shims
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

# --- Fast-path Optimization ---
# Manually resolve the default Node version and add it to PATH.
if [ -z "$NODE_VERSION_PATH" ]; then
  NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ -f "$NVM_DIR/alias/default" ]; then
    # Read default alias and resolve up to 3 levels (e.g., default -> 22 -> v22.x.x)
    read -r RESOLVED_VER < "$NVM_DIR/alias/default"
    [ -f "$NVM_DIR/alias/$RESOLVED_VER" ] && read -r RESOLVED_VER < "$NVM_DIR/alias/$RESOLVED_VER"
    [ -f "$NVM_DIR/alias/$RESOLVED_VER" ] && read -r RESOLVED_VER < "$NVM_DIR/alias/$RESOLVED_VER"

    # Standardize version string
    case "$RESOLVED_VER" in
      v*) ;;
      *) RESOLVED_VER="v$RESOLVED_VER" ;;
    esac

    # Find the matching directory using shell globbing (avoiding 'ls' and 'sort -V' for portability/speed)
    NODE_BIN_DIR=""
    for dir in "$NVM_DIR/versions/node/$RESOLVED_VER"*; do
      if [ -d "$dir/bin" ]; then
        NODE_BIN_DIR="$dir"
      fi
    done

    if [ -n "$NODE_BIN_DIR" ]; then
      export PATH="$NODE_BIN_DIR/bin:$PATH"
      export NODE_VERSION_PATH="$NODE_BIN_DIR/bin"
    fi
  fi
fi

# Shim 'nvm' to trigger full load.
nvm() { load_nvm; nvm "$@"; }

# If fast-path failed, we MUST shim node/npm to ensure they trigger NVM load.
# Even if fast-path SUCCEEDED, we shim them to ensure that calling them triggers
# full NVM load if needed (e.g. for environment variables NVM might set),
# but we use 'command' to skip the shim once it's called.
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
