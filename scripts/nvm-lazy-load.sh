# ⚡ Bolt: Lazy load NVM with fast-path resolution
# This reduces shell startup time and first-call latency.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/bash_completion"
  fi
}

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # If we already resolved a path, just use it
  if [ -n "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    command "$@"
    return
  fi

  local _version=""
  if [ -s "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")
  fi

  # Basic alias resolution (up to 5 levels)
  local _i=0
  while [ -n "$_version" ] && [ -s "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version")
    _i=$((_i + 1))
  done

  if [ -n "$_version" ]; then
    # Clean version string (remove 'v' if present for matching)
    local _version_clean="${_version#v}"
    local _dir=""

    # Try to find the directory. sort -V is best but might not be available.
    if command -v sort >/dev/null 2>&1 && printf "v1\nv2" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  load_nvm
  "$@"
}

# nvm command ALWAYS triggers full load
nvm() { load_nvm; nvm "$@"; }

# Node-related commands use fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
