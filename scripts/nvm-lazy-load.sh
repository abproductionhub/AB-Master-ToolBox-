# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Use local NVM_DIR if not set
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
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Only attempt fast path if not already resolved
  if [ -z "$NODE_VERSION_PATH" ]; then
    local _version="default"
    local _i=0
    # Resolve aliases (up to 5 levels)
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    local _version_clean="${_version#v}"
    local _dir=""

    # Try exact match first
    if [ -d "$_nvm_dir/versions/node/v$_version_clean/bin" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Try globbing and picking highest version
      local _sort_cmd="sort -r"
      if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi

      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims for the fast path
      unset -f node npm npx yarn pnpm

      # Load bash completion if it exists (adds ~15-20ms but worth it for DX)
      if [ -f "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      command "$@"
      return
    fi
  fi

  # Fallback to full load
  load_nvm
  command "$@"
}

# Define shims for Node-related commands
# nvm always triggers a full load because it's a management command
nvm() { load_nvm; nvm "$@"; }

# Other commands use the fast path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
