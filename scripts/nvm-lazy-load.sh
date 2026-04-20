# ⚡ Bolt: Lazy load NVM with a fast-path for the default Node version
# This reduces shell startup time and eliminates the "first-call" delay
# by prepending the default Node version to PATH immediately.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -d "$NVM_DIR" ] && [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -d "$NVM_DIR" ] && [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/bash_completion"
  fi
}

# --- Fast-path resolution ---
# We try to find the default Node version's bin directory and add it to PATH.
# This avoids the ~250ms overhead of sourcing nvm.sh on the first 'node' call.

if [ -n "$NVM_DIR" ] && [ -z "$NODE_VERSION_PATH" ] && [ -s "$NVM_DIR/alias/default" ]; then
  # Resolve the default alias (can be nested like lts/iron -> v20.20.1)
  # We limit recursion to 3 levels for safety and speed.
  RESOLVED_VERSION=$(cat "$NVM_DIR/alias/default")
  ITER=0
  while [ -s "$NVM_DIR/alias/$RESOLVED_VERSION" ] && [ "$ITER" -lt 3 ]; do
    read -r RESOLVED_VERSION < "$NVM_DIR/alias/$RESOLVED_VERSION"
    ITER=$((ITER + 1))
  done

  # Normalize to 'v' prefix if it's a simple version number
  case "$RESOLVED_VERSION" in
    v*) ;;
    *) RESOLVED_VERSION="v$RESOLVED_VERSION" ;;
  esac

  # Find the matching version directory.
  # We use 'ls' and 'sort -V' (with fallback to standard 'sort')
  # to find the best match for the alias.
  # e.g., if alias is 'v22', it matches 'v22.22.1'
  if MATCHING_VERSION=$(ls "$NVM_DIR/versions/node/" 2>/dev/null | grep "^$RESOLVED_VERSION" | sort -V 2>/dev/null | tail -n 1) && [ -n "$MATCHING_VERSION" ]; then
    export NODE_VERSION_PATH="$NVM_DIR/versions/node/$MATCHING_VERSION/bin"
  else
    # Fallback for systems without sort -V (like macOS/BSD)
    MATCHING_VERSION=$(ls "$NVM_DIR/versions/node/" 2>/dev/null | grep "^$RESOLVED_VERSION" | sort | tail -n 1)
    if [ -n "$MATCHING_VERSION" ]; then
      export NODE_VERSION_PATH="$NVM_DIR/versions/node/$MATCHING_VERSION/bin"
    fi
  fi

  if [ -n "$NODE_VERSION_PATH" ] && [ -d "$NODE_VERSION_PATH" ]; then
    export PATH="$NODE_VERSION_PATH:$PATH"
  fi
fi

# Shim 'nvm' to always load the full environment
nvm() { load_nvm; nvm "$@"; }

# If we haven't successfully added a Node path, we must shim the commands.
# If we DID add it, we only shim nvm. Core commands (node, npm, npx, yarn, pnpm)
# will be picked up from the PATH we just updated.
if [ -z "$NODE_VERSION_PATH" ]; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
