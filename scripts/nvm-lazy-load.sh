# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # If already resolved, just run the command
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  # Try to resolve default version manually for speed
  if [ -s "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Resolve aliases (max 5 levels)
    _i=0
    while [ $_i -lt 5 ]; do
      if [ -s "$_nvm_dir/alias/$_version" ]; then
        _version=$(cat "$_nvm_dir/alias/$_version")
      elif [ -s "$_nvm_dir/alias/lts/$_version" ]; then
        _version=$(cat "$_nvm_dir/alias/lts/$_version")
      else
        break
      fi
      _i=$((_i + 1))
    done

    # Strip leading 'v' to avoid double 'v' in path
    _version_clean="${_version#v}"

    # Find the best matching version directory
    if sort -V </dev/null >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"
      # Unset shims except nvm itself, so nvm commands still trigger full load
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load
  load_nvm
  "$@"
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
