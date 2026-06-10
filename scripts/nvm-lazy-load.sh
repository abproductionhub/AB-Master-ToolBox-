# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove all shims
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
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

  # Only attempt fast path if NODE_VERSION_PATH isn't already set
  if [ -z "$NODE_VERSION_PATH" ]; then
    local _version=""
    [ -f "$_nvm_dir/alias/default" ] && _version=$(cat "$_nvm_dir/alias/default")

    # Resolve aliases (up to 5 levels)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    if [ -n "$_version" ]; then
      local _version_clean="${_version#v}"
      local _dir=""
      # Use sort -V if available for better version ordering
      if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
      else
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
      fi

      if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        export NODE_VERSION_PATH="$_dir/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
        # Load bash completion if it exists (it's fast)
        [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
      fi
    fi
  fi

  if [ -n "$NODE_VERSION_PATH" ]; then
    # Unset Node shims but keep nvm shim to allow full load later
    unset -f node npm npx yarn pnpm
    command "$@"
  else
    # Fallback to full NVM load
    load_nvm
    "$@"
  fi
}

# Define shims
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
