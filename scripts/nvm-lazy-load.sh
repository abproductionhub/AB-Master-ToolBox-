# ⚡ Bolt: Lazy load NVM with fast-path for the default Node version
# This reduces shell startup time and first-call latency.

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

# Fast-path: Pre-resolve the default Node version's bin path
# This allows 'node' and friends to run instantly without loading all of NVM.
if [ -n "$NVM_DIR" ] && [ -z "$NODE_VERSION_PATH" ]; then
  DEFAULT_VER=$(cat "$NVM_DIR/alias/default" 2>/dev/null)

  if [ -n "$DEFAULT_VER" ]; then
    # Resolve aliases (up to 3 levels: e.g., default -> lts/iron -> v20.20.1)
    for i in 1 2 3; do
      if [ -f "$NVM_DIR/alias/$DEFAULT_VER" ]; then
        DEFAULT_VER=$(cat "$NVM_DIR/alias/$DEFAULT_VER")
      elif [ -f "$NVM_DIR/alias/lts/$DEFAULT_VER" ]; then
        DEFAULT_VER=$(cat "$NVM_DIR/alias/lts/$DEFAULT_VER")
      else
        break
      fi
    done

    # Ensure version starts with 'v' for directory matching
    case "$DEFAULT_VER" in
      v*) ;;
      *) DEFAULT_VER="v$DEFAULT_VER" ;;
    esac

    # Find the actual version directory
    # We use 'ls -rd' to find the best match if DEFAULT_VER is a prefix
    NODE_DIR=$(ls -rd "$NVM_DIR/versions/node/$DEFAULT_VER"* 2>/dev/null | head -n 1)

    if [ -d "$NODE_DIR/bin" ]; then
      export NODE_VERSION_PATH="$NODE_DIR/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
    fi
  fi
fi

# Define shims for Node-related commands
# nvm always loads the full environment for management tasks
nvm() { load_nvm; nvm "$@"; }

# Node commands use the fast-path if available
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
