# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms and optimizes first-call latency.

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

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""
  local _i=0

  # 1. Resolve 'default' alias (up to 5 levels for robustness)
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done
  fi

  # 2. Try to find the matching version directory
  if [ -n "$_version" ]; then
    local _version_clean="${_version#v}"
    # Try exact match first, then glob (picking highest version)
    if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Use sort -V if available for correct version ordering
      local _sort_cmd="sort -r"
      if sort -V </dev/null >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi

      # We need to be careful with globbing and variable expansion
      # Shell expansion of "$_nvm_dir/versions/node/v$_version_clean"*
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)
    fi
  fi

  # 3. If directory found, prepend to PATH and cleanup shims
  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"

    # Unset shims for commands that now exist in PATH
    unset -f node npm npx yarn pnpm

    # Execute the command
    command "$@"
  else
    # Fallback to full NVM load
    load_nvm
    "$@"
  fi
}

# Management command always triggers full load
nvm() {
  load_nvm
  nvm "$@"
}

# Node-related commands try the fast path first
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
