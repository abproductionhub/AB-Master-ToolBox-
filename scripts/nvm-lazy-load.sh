# ⚡ Bolt: Lazy load NVM with fast-path for the default Node version.
# This reduces shell startup time and ensures instant access to Node.

# Fast-path: Resolve default Node version bin path and add to PATH
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  _nvm_target="default"
  # Manually resolve aliases to avoid slow subshells where possible
  if [ -f "$NVM_DIR/alias/$_nvm_target" ]; then
    read -r _nvm_target < "$NVM_DIR/alias/$_nvm_target"
    if [ -f "$NVM_DIR/alias/$_nvm_target" ]; then
      read -r _nvm_target < "$NVM_DIR/alias/$_nvm_target"
    elif [ -f "$NVM_DIR/alias/lts/$_nvm_target" ]; then
      read -r _nvm_target < "$NVM_DIR/alias/lts/$_nvm_target"
    fi
  fi

  # Normalize version (ensure 'v' prefix)
  case "$_nvm_target" in
    [0-9]*) _nvm_target="v$_nvm_target" ;;
  esac

  if [ -n "$_nvm_target" ]; then
    # Find the best matching version directory (e.g., v22 -> v22.22.1)
    # Only use one subshell for the version discovery
    _nvm_version_dir=$(ls -d "$NVM_DIR/versions/node/$_nvm_target"* 2>/dev/null | { sort -V 2>/dev/null || sort; } | tail -n 1)

    if [ -d "$_nvm_version_dir/bin" ]; then
      export NODE_VERSION_PATH="$_nvm_version_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
    fi
  fi
  unset _nvm_target _nvm_version_dir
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
nvm() { load_nvm; nvm "$@"; }

# Use fast-path for node-related commands if possible
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
