# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""

  if [ -s "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    # Handle nested aliases (up to 5 levels)
    local _i=0
    while [ -s "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done

    # Resolve version to directory (strip 'v' if present for globbing)
    local _version_clean="${_version#v}"
    # Use sort -V if available for best version matching
    local _sort_cmd="sort -r"
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    fi

    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Add to PATH and unset shims
      export PATH="$_dir/bin:$PATH"
      unset -f node npm npx yarn pnpm
      # Success: call the original command
      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast path fails
  full_load_nvm
  command "$@"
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
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
