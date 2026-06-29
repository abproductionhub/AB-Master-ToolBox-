# ⚡ Bolt: Fast-path NVM lazy loading
# Reduces first-call latency by manually resolving the default Node version
# and only sourcing the full NVM environment when management commands (nvm) are used.

full_load_nvm() {
  # Remove all shims to avoid recursion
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
  # If already resolved, just execute
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""

  # Resolve default alias (follow up to 5 levels for nested aliases like lts/*)
  if [ -s "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    local _i=0
    while [ -s "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done
  fi

  if [ -n "$_version" ]; then
    # Clean version string (remove leading 'v' if present)
    local _version_clean="${_version#v}"
    # Find matching directory, prioritizing highest version if multiple matches
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | \
           { printf "v1\nv2\n" | sort -V >/dev/null 2>&1 && sort -V -r || sort -r; } | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims (except nvm itself) so subsequent calls are direct
      unset -f node npm npx yarn pnpm

      # Source completion for DX (fast, ~1ms)
      # nvm bash_completion might check if 'nvm' function exists
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  full_load_nvm
  command "$@"
}

# nvm command always triggers full load to enable management features
nvm() { full_load_nvm; nvm "$@"; }

# Core commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
