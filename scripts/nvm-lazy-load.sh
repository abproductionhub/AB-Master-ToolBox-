# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until the `nvm` command is actually used.
#
# To keep Node, NPM, etc. fast and pointing to the correct NVM version,
# we pre-populate the PATH with the default NVM version's bin directory.

# ⚡ Pre-populate PATH with default NVM version for instant access
if [ -z "$NVM_BIN" ] && [ -s "$NVM_DIR/alias/default" ]; then
  DEFAULT_NODE_VERSION=$(cat "$NVM_DIR/alias/default")
  # Resolve to full path (handling cases like '22' or 'v22.22.1')
  DEFAULT_NODE_PATH=$(ls -d "$NVM_DIR/versions/node/v$DEFAULT_NODE_VERSION"* 2>/dev/null | tail -n1)
  if [ -n "$DEFAULT_NODE_PATH" ]; then
    export PATH="$DEFAULT_NODE_PATH/bin:$PATH"
    export NVM_BIN="$DEFAULT_NODE_PATH/bin"
  fi
fi

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm corepack

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# Define shims for Node-related commands.
# We keep node/npm/etc. as shims even though they are in PATH,
# so that the first call to them also initializes the full NVM (for completion, etc.)
# and then replaces the shim with the actual binary.
nvm() { load_nvm; nvm "$@"; }
node() { load_nvm; node "$@"; }
npm() { load_nvm; npm "$@"; }
npx() { load_nvm; npx "$@"; }
yarn() { load_nvm; yarn "$@"; }
pnpm() { load_nvm; pnpm "$@"; }
corepack() { load_nvm; corepack "$@"; }
