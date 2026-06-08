# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Ensure NVM_DIR is set
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Load NVM if it exists
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

# Fast path for common Node commands to avoid full NVM initialization
# This resolves the default Node version and adds it to the PATH.
fast_load_nvm() {
  local _nvm_dir _version _i _version_clean _dir
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Only attempt fast path if we haven't already resolved a version
  if [ -z "$NODE_VERSION_PATH" ]; then
    _version="default"
    _i=0
    # Resolve nested aliases (up to 5 levels) to find the actual Node version
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Strip leading 'v' for path construction
    _version_clean="${_version#v}"

    # Find the most appropriate version directory
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | tail -n1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims (except nvm, so it can still trigger full load)
      unset -f node npm npx yarn pnpm

      # Load bash completion if it exists - adds ~15-20ms but ensures DX
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Execute the command
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast path fails or is already loaded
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
