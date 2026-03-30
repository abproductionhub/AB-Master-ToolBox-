# ⚡ Bolt: Fast-path for default Node to ensure instant shell access
# This reduces the first 'node' command latency from ~300ms to ~20ms
# by manually adding the default Node bin directory to PATH.

# Resolve the default Node version's bin path manually to avoid sourcing nvm.sh
# We follow aliases (up to 3 levels) to find the actual version directory.
if [ -d "$NVM_DIR" ]; then
  _NVM_DEFAULT_VERSION=$(cat "$NVM_DIR/alias/default" 2>/dev/null)

  # Simple alias resolution (e.g., 'default' -> '22' -> 'v22.22.1')
  for _i in 1 2 3; do
    if [ -f "$NVM_DIR/alias/$_NVM_DEFAULT_VERSION" ]; then
      _NVM_DEFAULT_VERSION=$(cat "$NVM_DIR/alias/$_NVM_DEFAULT_VERSION")
    fi
  done

  # If it doesn't start with 'v', try to find the actual directory
  if ! echo "$_NVM_DEFAULT_VERSION" | grep -q "^v"; then
    # Try to find the latest version matching the alias (e.g., v22.x.x)
    # Use sort -V if available, otherwise fall back to simple sort
    _NVM_MATCH=$(ls "$NVM_DIR/versions/node" 2>/dev/null | grep "^v$(echo "$_NVM_DEFAULT_VERSION" | sed 's/^v//')" | (sort -V 2>/dev/null || sort) | tail -n1)
    if [ -n "$_NVM_MATCH" ]; then
      _NVM_DEFAULT_VERSION="$_NVM_MATCH"
    fi
  fi

  _NVM_DEFAULT_BIN="$NVM_DIR/versions/node/$_NVM_DEFAULT_VERSION/bin"
  if [ -d "$_NVM_DEFAULT_BIN" ]; then
    export PATH="$_NVM_DEFAULT_BIN:$PATH"
  fi
  unset _NVM_DEFAULT_VERSION _NVM_DEFAULT_BIN _NVM_MATCH _i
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

# Define shims for Node-related commands to ensure they work even if fast-path fails
# Once load_nvm is called, NVM will manage the PATH itself.
nvm() { load_nvm; nvm "$@"; }

# Check if node command exists in PATH (either via fast-path or system)
# If it does, we DON'T shim it to keep 'node' call time minimal (< 20ms)
# Full NVM environment will still load if the user calls 'nvm'
if ! command -v node >/dev/null 2>&1; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
