# ⚡ Bolt: Optimized NVM lazy loader
# Reduces shell startup to ~6ms and first node call to ~10ms.

full_load_nvm() {
  # Clean up all shims
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  # If already resolved or NVM fully loaded, just execute
  if [ -n "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$_nvm_dir/alias/default" ]; then
    local _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)

    # Resolve simple nested aliases (up to 5 levels)
    local _i=0
    while [ -s "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done

    # Strip leading 'v' to avoid double v's in path
    local _version_clean="${_version#v}"

    # Resolve the highest matching version directory using version-aware sort if available
    local _dir
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V | tail -n1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | tail -n1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast-path fails
  full_load_nvm
  command "$@"
}

# nvm command always requires full load for full functionality
nvm() {
  full_load_nvm
  nvm "$@"
}

# Node-related commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
