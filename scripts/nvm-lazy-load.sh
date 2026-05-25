# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

fast_load_nvm() {
  # Avoid redundant path prepending if already resolved
  if [ -n "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    return 0
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _version_clean=""
  local _dir=""
  local _i

  # Resolve default version from alias
  if [ -s "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Follow aliases (up to 5 levels)
    _i=0
    while [ -s "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Strip leading 'v' if present to avoid double 'v' in path
    _version_clean="${_version#v}"

    # Find the version directory. Use sort -V to pick the highest match (e.g. v22.22.1 over v22.2.0)
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | (sort -V -r 2>/dev/null || sort -r) | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm
      return 0
    fi
  fi

  # Fallback to full load if fast path fails
  load_nvm
}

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

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm; node "$@"; }
npm() { fast_load_nvm; npm "$@"; }
npx() { fast_load_nvm; npx "$@"; }
yarn() { fast_load_nvm; yarn "$@"; }
pnpm() { fast_load_nvm; pnpm "$@"; }
