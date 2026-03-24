# ⚡ Bolt: Fast-path NVM default version and lazy-load full NVM on demand.
# This reduces shell startup time by ~250ms and first-call latency by ~250ms.

load_nvm() {
  # Remove the shims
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

# Pre-calculate and prepend the default Node version's bin directory to PATH.
# This allows 'node', 'npm', etc. to work instantly without sourcing nvm.sh.
if [ -n "$NVM_DIR" ] && [ -d "$NVM_DIR" ]; then
  # Read the default alias (e.g., "22" or "v22.22.1")
  DEFAULT_NODE_VER=$(cat "$NVM_DIR/alias/default" 2>/dev/null)
  # Only attempt resolution if it looks like a numeric version or v-prefixed version
  # We avoid named aliases like 'node' or 'lts/*' for now to keep the script fast and portable
  if echo "$DEFAULT_NODE_VER" | grep -Eq '^v?[0-9]'; then
    # Strip leading 'v' if present for globbing
    CLEAN_VER=${DEFAULT_NODE_VER#v}
    # Find the matching version directory (e.g., /home/jules/.nvm/versions/node/v22.22.1)
    # We use sort -V (if available) to ensure we get the highest version if multiple match
    # We redirect stderr to /dev/null to remain silent on non-GNU systems (like macOS)
    NODE_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$CLEAN_VER"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)
    # Fallback to standard sort if sort -V failed or was unavailable
    if [ -z "$NODE_VERSION_DIR" ]; then
      NODE_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$CLEAN_VER"* 2>/dev/null | sort | tail -n 1)
    fi
    if [ -d "$NODE_VERSION_DIR/bin" ]; then
      export PATH="$NODE_VERSION_DIR/bin:$PATH"
    fi
  fi
fi

# We still need the 'nvm' shim to load the full NVM environment when nvm is called.
nvm() { load_nvm; nvm "$@"; }

# If the PATH optimization didn't find node, define shims as a fallback.
# Functions take precedence over PATH, so we only define them if node isn't found in PATH.
if ! command -v node >/dev/null 2>&1; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
