# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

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

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""

  # Try to resolve default version from alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  fi

  # Resolve nested aliases (e.g. lts/*) up to 5 levels
  local _i=0
  while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
    _i=$((_i + 1))
  done

  if [ -n "$_version" ]; then
    # Match version to directory. Handle 'v' prefix and globbing.
    local _version_clean="${_version#v}"
    # Find the best match (highest patch version if globbing)
    # Using sort -V if available for version-aware sorting
    if printf "v1\nv2" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
    fi
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Fast path: Prepend to PATH and unset shims (except nvm itself)
    export PATH="$_dir/bin:$PATH"
    unset -f node npm npx yarn pnpm
    # Re-run the command
    command "$@"
  else
    # Fallback to full load
    full_load_nvm
    "$@"
  fi
}

# Define shims for Node-related commands
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
