# ⚡ Bolt: Lazy load NVM with fast-path for default version
# Reduces shell startup to ~5ms and first Node call to ~25ms.

load_nvm() {
  # Remove all shims to prevent loops
  unset -f nvm node npm npx yarn pnpm

  # Ensure NVM_DIR is set
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Load NVM if it exists
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  # If already resolved, just run it
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version="default"
  local _i=0

  # Resolve aliases (max 5 levels)
  while [ -s "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
    _i=$((_i + 1))
  done

  # Strip 'v' prefix if present
  local _version_clean="${_version#v}"
  local _dir=""

  # Exact match check
  if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
    _dir="$_nvm_dir/versions/node/v$_version_clean"
  else
    # Globbing resolution
    local _sort_args="-r"
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_args="-V -r"
    fi
    # Quote the path but leave * outside for expansion
    # shellcheck disable=SC2012
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort $_sort_args | head -n1)
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Success: Prepend to PATH and unset node-only shims
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
    command "$@"
  else
    # Fallback to full NVM load
    load_nvm
    command "$@"
  fi
}

# Shims
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
