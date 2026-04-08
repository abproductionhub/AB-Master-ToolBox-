# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast-path: Try to find the default node version and add it to PATH immediately.
# This avoids the ~200ms delay of sourcing nvm.sh even on the first 'node' call,
# while still allowing 'nvm' commands to work by loading the full environment.
if [ -n "$NVM_DIR" ] && [ -d "$NVM_DIR" ]; then
  # Resolve the 'default' alias to a version string
  DEFAULT_VER=""
  if [ -f "$NVM_DIR/alias/default" ]; then
    DEFAULT_VER=$(cat "$NVM_DIR/alias/default")
  fi

  # Handle common nested aliases (like lts/*) up to 3 levels
  for i in 1 2 3; do
    if [ -f "$NVM_DIR/alias/$DEFAULT_VER" ]; then
      DEFAULT_VER=$(cat "$NVM_DIR/alias/$DEFAULT_VER")
    else
      break
    fi
  done

  if [ -n "$DEFAULT_VER" ]; then
    # Ensure version starts with 'v' for directory matching
    case "$DEFAULT_VER" in
      v*) ;;
      *) DEFAULT_VER="v$DEFAULT_VER" ;;
    esac

    # Find the matching version directory
    # If it's a partial version (e.g., 'v22'), find the latest matching one
    NODE_VERSION_DIR=""
    if [ -d "$NVM_DIR/versions/node/$DEFAULT_VER" ]; then
      NODE_VERSION_DIR="$NVM_DIR/versions/node/$DEFAULT_VER"
    else
      # Try to find the latest matching version (e.g., v22 -> v22.22.1)
      # We use 'ls -1' and 'sort -V' if available, or just 'sort'
      MATCHING_VER=$(ls -1 "$NVM_DIR/versions/node/" 2>/dev/null | grep "^$DEFAULT_VER" | sort -V 2>/dev/null | tail -n 1)
      if [ -z "$MATCHING_VER" ]; then
         MATCHING_VER=$(ls -1 "$NVM_DIR/versions/node/" 2>/dev/null | grep "^$DEFAULT_VER" | sort -r | head -n 1)
      fi
      if [ -n "$MATCHING_VER" ]; then
        NODE_VERSION_DIR="$NVM_DIR/versions/node/$MATCHING_VER"
      fi
    fi

    if [ -d "$NODE_VERSION_DIR/bin" ]; then
      # Add to PATH and track it so we don't add it multiple times
      if [ -z "$NODE_VERSION_PATH" ]; then
        export NODE_VERSION_PATH="$NODE_VERSION_DIR/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
      fi
    fi
  fi
fi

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
# For nvm itself, always load the full environment
nvm() {
  load_nvm
  nvm "$@"
}

# For other commands, we check if they are already in the PATH (via fast-path)
# but we MUST NOT use 'command -v' as it might return the function itself in some shells.
# Instead, we check if NODE_VERSION_PATH is set as an indicator that the fast-path was successful.
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
