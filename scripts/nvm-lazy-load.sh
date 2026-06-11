# ⚡ Bolt: Lazy load NVM and optimize first command latency
# This maintains fast shell startup and reduces the latency of the first
# Node-related command by bypassing the full NVM initialization when possible.

# Global variable to track if we've already resolved a version path
export NODE_VERSION_PATH=""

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
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # If already loaded or PATH already contains a node bin, just execute
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return $?
  fi

  # Attempt to find the default version directory
  _version=""
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  fi

  # Resolve aliases (max 5 levels to prevent infinite loops)
  _i=0
  while [ -n "$_version" ] && [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
    _i=$((_i + 1))
  done

  if [ -n "$_version" ]; then
    # Strip leading 'v' if present for searching
    _version_clean="${_version#v}"

    # Check if sort -V (version sort) is supported
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    else
      _sort_cmd="sort -r"
    fi

    # Find the matching version directory
    # We use glob expansion to handle partial versions (e.g., '22' matching 'v22.22.1')
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims (except nvm which still needs full load for management)
      unset -f node npm npx yarn pnpm

      # Source bash_completion if it exists (very fast)
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      command "$@"
      return $?
    fi
  fi

  # Fallback to full load if fast-path fails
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
