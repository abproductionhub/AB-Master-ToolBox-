# ⚡ Bolt: Fast-path NVM lazy loading
# This reduces the latency of the FIRST node command execution by manually
# resolving the default version instead of sourcing the full nvm.sh (~250ms).

_nvm_dir="${NVM_DIR:-$HOME/.nvm}"

full_load_nvm() {
  # Remove all shims before loading real NVM
  unset -f nvm node npm npx yarn pnpm
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  # If NODE_VERSION_PATH is set, we've already done this
  [ -n "$NODE_VERSION_PATH" ] && return

  local _version _dir _i _version_clean
  _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)

  # Resolve aliases (max 5 levels)
  for _i in 1 2 3 4 5; do
    if [ -s "$_nvm_dir/alias/$_version" ]; then
      _version=$(cat "$_nvm_dir/alias/$_version")
    else
      break
    fi
  done

  if [ -n "$_version" ]; then
    _version_clean="${_version#v}"
    # Attempt to find the matching version directory
    # We use sort -V if available for correct version ordering
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"
      # Unset shims (except nvm which always needs full load)
      unset -f node npm npx yarn pnpm
      # Load bash completion for DX if it exists
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi
      return 0
    fi
  fi

  # Fallback to full load
  full_load_nvm
}

# Define shims
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
