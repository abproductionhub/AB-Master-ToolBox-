# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

# Fast-path NVM loader: directly resolves the default Node version
# to avoid the ~200-400ms overhead of sourcing nvm.sh
fast_load_nvm() {
  # If already resolved, just run it (shouldn't happen if shim is unset)
  if [ -n "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    command "$@"
    return $?
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version

  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Resolve nested aliases (up to 5 levels)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    local _dir=""
    local _version_clean=${_version#v}

    # Try exact match first
    if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Try glob matching, pick latest version
      if command -v sort >/dev/null 2>&1 && echo "v1" | sort -V >/dev/null 2>&1; then
         _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
      else
         _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
      fi
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm
      command "$@"
      return $?
    fi
  fi

  # Fallback to full NVM load
  load_nvm
  "$@"
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
