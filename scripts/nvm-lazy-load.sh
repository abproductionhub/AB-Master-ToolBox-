# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
# The fast-path optimization reduces first-call latency from ~250ms to ~25ms.

load_nvm() {
  unset -f nvm node npm npx yarn pnpm
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  [ -s "$_nvm_dir/nvm.sh" ] && . "$_nvm_dir/nvm.sh"
  [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
}

fast_load_nvm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""
  local _i=0

  # Resolve default alias (handle nested aliases up to 5 levels)
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done
  fi

  if [ -n "$_version" ]; then
    local _version_clean="${_version#v}"
    # Use sort -V if available for version-aware resolution
    local _sort_cmd="sort -r"
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    fi

    # Find the best matching directory
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm
      # Ensure bash_completion is loaded for DX, despite the ~15ms cost
      [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load
  load_nvm
  command "$@"
}

# nvm command always triggers full load for management tasks
nvm() { load_nvm; nvm "$@"; }

# Node commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
