# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

fast_load_nvm() {
  # If NODE_VERSION_PATH is already set, we've already done this
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version
  local _dir

  # Try to find the default version from the alias file
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    # Handle nested aliases (up to 5 levels)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done
  fi

  # If we have a version, find its bin directory
  if [ -n "$_version" ]; then
    # Strip leading 'v' if present to avoid double 'v' in path
    local _version_clean="${_version#v}"

    # Try exact match first, then glob if needed
    if [ -d "$_nvm_dir/versions/node/v$_version_clean/bin" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean/bin"
    else
      # Check for sort -V support
      local _sort_cmd="sort -r"
      if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi
      # Find the highest version that matches the alias
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)
      if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        _dir="$_dir/bin"
      else
        _dir=""
      fi
    fi
  fi

  if [ -n "$_dir" ]; then
    # Fast path: Prepend to PATH and unset shims (except nvm)
    export PATH="$_dir:$PATH"
    export NODE_VERSION_PATH="$_dir"
    unset -f node npm npx yarn pnpm
    # nvm is NOT unset because it's used for management and should trigger full_load_nvm
    command "$@"
  else
    # Fallback to full load
    full_load_nvm
    command "$@"
  fi
}

full_load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm
  unset NODE_VERSION_PATH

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
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
