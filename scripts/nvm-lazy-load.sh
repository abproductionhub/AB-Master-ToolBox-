# ⚡ Bolt: Fast-path NVM loader to reduce first-call latency
# This optimizes the first execution of Node commands by manually resolving
# the default version instead of sourcing the full NVM initialization script.

_nvm_dir="${NVM_DIR:-$HOME/.nvm}"

load_nvm() {
  # Remove all shims to trigger full NVM environment
  unset -f nvm node npm npx yarn pnpm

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
  # Avoid redundant resolution if already set
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _version _dir _i
  _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)

  # Resolve up to 5 levels of aliases (e.g., lts/iron -> v20.10.0)
  for _i in 1 2 3 4 5; do
    if [ -n "$_version" ] && [ -s "$_nvm_dir/alias/$_version" ]; then
      _version=$(cat "$_nvm_dir/alias/$_version")
    else
      break
    fi
  done

  if [ -n "$_version" ]; then
    # Strip leading 'v' to avoid 'vv22' in paths
    local _version_clean="${_version#v}"
    local _sort_cmd="sort -r"
    # Check for 'sort -V' support (version-aware sort)
    if printf "1\n2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    fi

    # Find the highest matching version directory
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Load bash completion to ensure DX (shell completion) is maintained
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Unset shims (except nvm) to bypass them for future calls in this session
      unset -f node npm npx yarn pnpm

      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  load_nvm
  command "$@"
}

# Management command always triggers full NVM load
nvm() { load_nvm; nvm "$@"; }

# Node-related commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
