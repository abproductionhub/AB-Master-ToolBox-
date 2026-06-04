# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
# It also includes a fast-path for the first command to avoid the full NVM load latency.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "${NVM_DIR:-$HOME/.nvm}/nvm.sh" ]; then
    . "${NVM_DIR:-$HOME/.nvm}/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "${NVM_DIR:-$HOME/.nvm}/bash_completion" ]; then
    . "${NVM_DIR:-$HOME/.nvm}/bash_completion"
  fi
}

fast_load_nvm() {
  # If we've already resolved a path, just run the command
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir _version _i _version_clean _dir
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Try to find the default version
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Resolve aliases (up to 5 levels)
    _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Clean version string (remove 'v' prefix if present for directory lookup)
    _version_clean="${_version#v}"

    # Find the version directory. We use globbing to match minor/patch versions.
    # We use sort -V to get the highest version if multiple matches exist.
    _dir=""
    if [ -n "$_version_clean" ]; then
      # Check for exact match or glob
      if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
        _dir="$_nvm_dir/versions/node/v$_version_clean"
      else
        # Try globbing
        # shellcheck disable=SC2086
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | (sort -V -r 2>/dev/null || sort -r) | head -n 1)
      fi
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Fast path: Prepend to PATH and unset shims
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims for these commands as they are now in PATH
      unset -f node npm npx yarn pnpm

      # Load bash completion if it exists to maintain DX
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Execute the command
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast path fails
  load_nvm
  "$@"
}

# Define shims for Node-related commands
# nvm always triggers full load because it might be used to change versions
nvm() { load_nvm; nvm "$@"; }

# These can use the fast path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
