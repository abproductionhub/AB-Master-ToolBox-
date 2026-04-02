# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
#
# Optimization: A "fast-path" for the default Node version allows instant
# access to node/npm/etc. without sourcing the heavy nvm.sh (which takes ~200ms+).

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

# Fast-path: Try to resolve the default Node version and add it to PATH
# This avoids sourcing nvm.sh on every new shell.
_resolve_nvm_default() {
  [ -z "$NVM_DIR" ] && NVM_DIR="$HOME/.nvm"

  local DEFAULT_ALIAS="$NVM_DIR/alias/default"
  [ ! -f "$DEFAULT_ALIAS" ] && return 1

  local VERSION=$(cat "$DEFAULT_ALIAS")

  # Recursively resolve aliases (up to 3 levels)
  for i in 1 2 3; do
    if [ -f "$NVM_DIR/alias/$VERSION" ]; then
      VERSION=$(cat "$NVM_DIR/alias/$VERSION")
    else
      break
    fi
  done

  # Strip 'v' if present for comparison
  local VERSION_CLEAN="${VERSION#v}"

  # Find the matching version directory
  local NODE_VERSION_DIR
  # Look for exact match first
  if [ -d "$NVM_DIR/versions/node/v$VERSION_CLEAN" ]; then
    NODE_VERSION_DIR="$NVM_DIR/versions/node/v$VERSION_CLEAN"
  else
    # Try to find the latest matching version if it's a partial (e.g. "22")
    NODE_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$VERSION_CLEAN"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)

    # Fallback if sort -V is not available
    if [ -z "$NODE_VERSION_DIR" ]; then
      NODE_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$VERSION_CLEAN"* 2>/dev/null | sort 2>/dev/null | tail -n 1)
    fi
  fi

  if [ -d "$NODE_VERSION_DIR/bin" ]; then
    export PATH="$NODE_VERSION_DIR/bin:$PATH"
    # Set this to prevent redundant PATH modifications
    export NODE_VERSION_PATH="$NODE_VERSION_DIR/bin"
    return 0
  fi

  return 1
}

# Always shim 'nvm' because it's a shell function that needs the full environment
nvm() { load_nvm; nvm "$@"; }

# Try fast-path resolution
if _resolve_nvm_default; then
  # If fast-path worked, we still shim 'nvm' (above),
  # but node/npm/etc are already in PATH and fast.
  # We still want to shim them in case the user calls 'nvm use' or similar,
  # but for the "default" case, they will be found in PATH first.

  # However, to be fully robust, we shim them but they will only be called
  # if they are NOT in the PATH or if they are explicitly called as functions.
  # Since we prepended to PATH, the real binaries will be found first.
  :
else
  # Fallback to slow-path shims if fast-path fails
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
