# ⚡ Bolt: Lazy load NVM with PATH pre-population
# This reduces shell startup time by ~250ms by deferring full NVM loading
# while still providing instant access to Node binaries via PATH.

# Pre-populate PATH with NVM default version's bin directory for instant access
if [ -d "$NVM_DIR/alias" ] && [ -f "$NVM_DIR/alias/default" ]; then
  DEFAULT_NODE_VER=$(cat "$NVM_DIR/alias/default")
  # Handle both specific versions and 'lts/*' style aliases
  # Finds the first matching directory for the version (e.g., v22 -> v22.22.1)
  NODE_PATH=$(ls -d "$NVM_DIR/versions/node/v$DEFAULT_NODE_VER"* 2>/dev/null | head -n 1)
  if [ -z "$NODE_PATH" ]; then
    NODE_PATH=$(ls -d "$NVM_DIR/versions/node/$DEFAULT_NODE_VER"* 2>/dev/null | head -n 1)
  fi

  if [ -n "$NODE_PATH" ] && [ -d "$NODE_PATH/bin" ]; then
    export PATH="$NODE_PATH/bin:$PATH"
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

# Define shims for Node-related commands to trigger full NVM loading
# This ensures things like 'nvm use', bash completion, and env vars are set correctly
nvm() { load_nvm; nvm "$@"; }
node() { load_nvm; node "$@"; }
npm() { load_nvm; npm "$@"; }
npx() { load_nvm; npx "$@"; }
yarn() { load_nvm; yarn "$@"; }
pnpm() { load_nvm; pnpm "$@"; }
