# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove all shims to prevent recursion
  unset -f nvm node npm npx yarn pnpm fast_load_nvm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/bash_completion"
  fi
}

fast_load_nvm() {
  # If NODE_VERSION_PATH is already set, we've already done this.
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version
  local _dir
  local _i=0

  # 1. Resolve 'default' alias (up to 5 levels)
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done
  fi

  # 2. Find the version directory
  if [ -n "$_version" ]; then
    # Clean 'v' prefix if present to avoid double 'v' (e.g. /.../vv22)
    local _version_clean="${_version#v}"

    # Check if 'sort -V' is available for version-aware sorting
    local _sort_cmd="sort -r"
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    fi

    # Glob for the version directory and pick the highest match
    # shellcheck disable=SC2012
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Prepend to PATH and track it
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"

      # Unset shims so subsequent calls are direct (except nvm)
      unset -f node npm npx yarn pnpm

      # Load bash completion for DX (~15-20ms overhead, but worth it)
      if [ -s "$_nvm_dir/bash_completion" ]; then
        # shellcheck disable=SC1091
        . "$_nvm_dir/bash_completion"
      fi

      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast path fails
  load_nvm
  command "$@"
}

# Define shims for Node-related commands using the fast path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }

# nvm command always triggers full load to manage environment
nvm() { load_nvm; nvm "$@"; }
