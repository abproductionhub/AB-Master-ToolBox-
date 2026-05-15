# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Define NVM_DIR if not already set
[ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

load_nvm() {
  # Remove all shims
  unset -f nvm node npm npx yarn pnpm fast_load_nvm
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

# Fast-path for common Node commands to avoid full NVM load overhead (~20ms vs ~250ms)
fast_load_nvm() {
  # If we've already resolved a path in this session, just use it
  if [ -n "$NODE_VERSION_PATH" ]; then
    PATH="$NODE_VERSION_PATH:$PATH"
    command "$@"
    return
  fi

  local _nvm_dir="$NVM_DIR"
  local _version
  local _i=0

  # Resolve 'default' alias manually (supports nested aliases up to 5 levels)
  if [ -f "$_nvm_dir/alias/default" ]; then
    read -r _version < "$_nvm_dir/alias/default"
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      read -r _version < "$_nvm_dir/alias/$_version"
      _i=$((_i + 1))
    done
  fi

  if [ -n "$_version" ]; then
    local _dir
    local _version_clean="${_version#v}"

    # Find the best matching version directory
    # We use sort -V to ensure we pick the highest version if multiple match the prefix
    if command -v sort >/dev/null 2>&1 && printf "v1\nv2" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Success! Update PATH and export the path for future calls
      export NODE_VERSION_PATH="$_dir/bin"
      PATH="$NODE_VERSION_PATH:$PATH"

      # Remove shims for node-related binaries but KEEP nvm shim
      unset -f node npm npx yarn pnpm

      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  load_nvm
  command "$@"
}

# Define shims
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
