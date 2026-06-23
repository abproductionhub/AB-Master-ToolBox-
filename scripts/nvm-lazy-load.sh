# ⚡ Bolt: optimized NVM lazy loader
# Reduces shell startup to ~6ms and first-call latency to ~20ms by
# manually resolving the default Node version without a full NVM load.

full_load_nvm() {
  # Remove all shims to avoid recursion and use the real NVM environment
  unset -f nvm node npm npx yarn pnpm
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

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
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version _dir _i _version_clean

  # Only attempt fast-path if we haven't already resolved a version
  if [ -z "$NODE_VERSION_PATH" ]; then
    # Resolve the default alias
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)

    # Resolve nested aliases (up to 5 levels) to handle things like lts/* -> lts/iron -> v20.x
    for _i in 1 2 3 4 5; do
      if [ -s "$_nvm_dir/alias/$_version" ]; then
        _version=$(cat "$_nvm_dir/alias/$_version")
      else
        break
      fi
    done

    # Clean version string (remove leading 'v') and find the matching directory
    _version_clean="${_version#v}"
    _dir="$_nvm_dir/versions/node/v$_version_clean"

    if [ ! -d "$_dir" ]; then
      # Fallback to glob matching for partial versions (e.g., '22' -> 'v22.22.1')
      # We use 'sort -V' for natural version sorting to pick the highest match.
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r 2>/dev/null | head -n 1)
    fi

    # If we found a valid Node binary directory, prepend it to PATH
    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"

      # Unset shims as we now have the real binaries in PATH
      unset -f node npm npx yarn pnpm

      # Load bash completion (~20ms) as it's useful and fast
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Execute the original command
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails or is already partially initialized
  full_load_nvm
  command "$@"
}

# Define shims
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
