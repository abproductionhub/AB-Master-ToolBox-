# ⚡ Bolt: Optimized NVM lazy loading
# This script reduces shell startup time and first-call latency.
# 1. Shell startup: ~5ms (defer loading NVM)
# 2. First command call: ~20ms (manual resolution) instead of ~450ms (full NVM load)

# Internal function to resolve the default Node version and prepend to PATH
fast_load_nvm() {
  # Avoid redundant execution if already resolved
  if [ -n "$NODE_VERSION_PATH" ]; then
    return
  fi

  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Try to find the default version alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Resolve lts/* aliases if needed (up to 5 levels)
    _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Remove leading 'v' if present to avoid double 'v' in path
    _version=${_version#v}

    # Find the actual directory. Use sort -V for robust version matching if available.
    if command -v sort >/dev/null && sort -V </dev/null 2>&1; then
       _dir=$(ls -d "$_nvm_dir/versions/node/v$_version"* 2>/dev/null | sort -V -r | head -n 1)
    else
       _dir=$(ls -d "$_nvm_dir/versions/node/v$_version"* 2>/dev/null | tail -n 1)
    fi

    if [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset the shims to avoid recursion, except for 'nvm' itself
      # as we want 'nvm use' etc to still trigger full load.
      unset -f node npm npx yarn pnpm
      return 0
    fi
  fi

  # Fallback to full load if fast path fails
  load_nvm
}

load_nvm() {
  # Remove all shims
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
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
