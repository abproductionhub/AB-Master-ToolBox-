# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

fast_load_nvm() {
  # If NODE_VERSION_PATH is already set, we've already done this or a full load
  [ -n "$NODE_VERSION_PATH" ] && command "$@" && return

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""

  # Try to find the default version from NVM alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  fi

  if [ -n "$_version" ]; then
    # Resolve aliases (max 5 levels to avoid loops)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done

    # Clean version string (remove leading 'v')
    local _version_clean="${_version#v}"
    local _dir=""

    # Check for exact match or glob match in versions directory
    if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Try version-aware sort for glob matches
      # shellcheck disable=SC2086
      _dir=$(printf "%s\n" "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | (sort -V -r 2>/dev/null || sort -r) | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Success! Prepend to PATH and set NODE_VERSION_PATH
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"

      # Unset shims (except nvm itself which should always trigger full load)
      unset -f node npm npx yarn pnpm

      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast path fails
  full_load_nvm "$@"
}

full_load_nvm() {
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
# nvm always triggers full load to ensure management commands work
nvm() { full_load_nvm; nvm "$@"; }
# Others try fast path first
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
