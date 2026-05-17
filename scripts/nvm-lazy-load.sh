# ⚡ Bolt: Optimized NVM lazy loading
# Reduces shell startup AND first-call latency by using a fast-path for the default version.

# Original slow loader for NVM management commands
load_nvm() {
  unset -f nvm node npm npx yarn pnpm
  unset NODE_VERSION_PATH

  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# Fast loader for Node commands
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""
  local _i=0

  # Resolve default version alias (max 5 levels)
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")
    for _i in 1 2 3 4 5; do
      if [ -f "$_nvm_dir/alias/$_version" ]; then
        _version=$(cat "$_nvm_dir/alias/$_version")
      else
        break
      fi
    done
  fi

  if [ -n "$_version" ]; then
    # Clean version string (remove leading 'v')
    local _version_clean="${_version#v}"

    # Use alphabetical sort as a safe fallback if sort -V is not available
    local _sort_cmd="sort"
    if sort -V </dev/null >/dev/null 2>&1; then
      _sort_cmd="sort -V"
    fi

    # Find the best matching installed version directory
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | tail -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Fast path: manually update PATH and unset Node shims
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm

      # Execute the original command
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast path fails
  load_nvm
  "$@"
}

# Define shims
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
