# ⚡ Bolt: Optimized NVM lazy loading for instant Node access
# This provides a "fast-path" for the default Node version by manually
# adding it to the PATH, while keeping NVM lazy-loaded for version management.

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

# Pre-calculate the default Node path to avoid sourcing NVM until needed
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  DEFAULT_NODE_VERSION=$(cat "$NVM_DIR/alias/default" 2>/dev/null)

  # Resolve aliases if they point to other aliases (like lts/iron -> v20.x)
  # Max 3 levels of depth to avoid infinite loops
  COUNT=0
  while [ -f "$NVM_DIR/alias/$DEFAULT_NODE_VERSION" ] && [ $COUNT -lt 3 ]; do
    DEFAULT_NODE_VERSION=$(cat "$NVM_DIR/alias/$DEFAULT_NODE_VERSION")
    COUNT=$((COUNT + 1))
  done

  if [ -n "$DEFAULT_NODE_VERSION" ]; then
    # Strip 'v' if present for directory matching
    VERSION_DIR_PATTERN="${DEFAULT_NODE_VERSION#v}"

    # Find the actual directory for this version.
    # Use sort -V for natural version sorting if multiple matches exist (more portable than ls -v)
    # Fallback to standard sort if sort -V is not supported.
    NODE_BIN_DIR=$(ls -d "$NVM_DIR/versions/node/v$VERSION_DIR_PATTERN"* 2>/dev/null | (sort -V 2>/dev/null || sort) | tail -n 1)/bin

    if [ -d "$NODE_BIN_DIR" ]; then
      export PATH="$NODE_BIN_DIR:$PATH"
      export NODE_VERSION_PATH="$NODE_BIN_DIR"
    fi
  fi
fi

# Define shims for Node-related commands as a fallback and to load full NVM
# If the fast-path above succeeded, these commands will be found in $PATH first.
# If they are NOT found in $PATH (e.g., path resolution failed), the shims will trigger load_nvm.
nvm() { load_nvm; nvm "$@"; }

# Only shim others if they are not already available on the PATH
# This ensures that if the fast-path failed, we still have access to Node via shims.
if ! command -v node >/dev/null 2>&1; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
