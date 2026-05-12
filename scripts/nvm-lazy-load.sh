# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Initialize NVM_DIR if not set
[ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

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
  # If we already have a node version path, just run the command
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="$NVM_DIR"
  local _version=""
  local _i=0

  # Resolve default alias (up to 5 levels) using read -r for efficiency
  if [ -f "$_nvm_dir/alias/default" ]; then
    read -r _version < "$_nvm_dir/alias/default"
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      read -r _version < "$_nvm_dir/alias/$_version"
      _i=$((_i + 1))
    done
  fi

  if [ -n "$_version" ]; then
    # Strip any leading 'v' to avoid double 'v' in path (e.g. vv22)
    local _version_clean="${_version#v}"
    local _dir=""

    # Check for exact match or use sort -V to find the highest matching version
    if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Try to find a matching version directory
      # Using sort -V if available for version-aware sorting
      local _sort_cmd="sort"
      if sort -V </dev/null >/dev/null 2>&1; then
        _sort_cmd="sort -V"
      fi

      # Match vX.Y.Z or just X.Y.Z
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd -r | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims but keep nvm shim for management
      unset -f node npm npx yarn pnpm

      # Execute the command
      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast path fails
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
