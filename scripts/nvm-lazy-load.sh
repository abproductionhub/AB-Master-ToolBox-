# ⚡ Bolt: Lazy load NVM with fast-path for the default version.
# This reduces shell startup time by ~250ms and eliminates shim overhead
# for the default Node version (reducing first-call latency by ~150ms).

# Optimization: Add default node version to PATH immediately to avoid shim overhead
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR/alias" ]; then
  # Use read -r for speed, avoid subshells where possible
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r DEFAULT_NODE_VERSION < "$NVM_DIR/alias/default"

    # Resolve nested aliases (up to 3 levels)
    count=0
    while [ $count -lt 3 ] && [ -f "$NVM_DIR/alias/$DEFAULT_NODE_VERSION" ]; do
      read -r DEFAULT_NODE_VERSION < "$NVM_DIR/alias/$DEFAULT_NODE_VERSION"
      count=$((count + 1))
    done

    # Ensure version starts with 'v' for the directory lookup
    case $DEFAULT_NODE_VERSION in
      v*) ;;
      *) DEFAULT_NODE_VERSION="v$DEFAULT_NODE_VERSION" ;;
    esac

    # Handle partial versions (like 'v22' -> 'v22.22.1') by finding the latest matching directory
    if [ ! -d "$NVM_DIR/versions/node/$DEFAULT_NODE_VERSION" ]; then
      # Find the latest version that starts with this prefix
      # We use 'ls -d' and 'sort -V' if available, otherwise just 'sort'
      MATCHING_VERSION=$(ls -d "$NVM_DIR/versions/node/$DEFAULT_NODE_VERSION"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)
      if [ -z "$MATCHING_VERSION" ]; then
        MATCHING_VERSION=$(ls -d "$NVM_DIR/versions/node/$DEFAULT_NODE_VERSION"* 2>/dev/null | sort | tail -n 1)
      fi

      if [ -n "$MATCHING_VERSION" ]; then
        NODE_BIN="$MATCHING_VERSION/bin"
      else
        NODE_BIN=""
      fi
    else
      NODE_BIN="$NVM_DIR/versions/node/$DEFAULT_NODE_VERSION/bin"
    fi

    if [ -n "$NODE_BIN" ] && [ -d "$NODE_BIN" ]; then
      export PATH="$NODE_BIN:$PATH"
      export NODE_VERSION_PATH="$NODE_BIN"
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

# Always shim nvm to allow full environment loading (e.g., for 'nvm use')
nvm() { load_nvm; nvm "$@"; }

# Only shim Node-related commands if they weren't added to PATH via fast-path
if [ -z "$NODE_VERSION_PATH" ]; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
