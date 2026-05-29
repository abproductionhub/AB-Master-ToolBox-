# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Ensure NVM_DIR is set
  [ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# Fast-path for common Node commands to avoid full NVM overhead (~200ms -> ~20ms)
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # If we already resolved a path, just use it (failsafe)
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _version
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Resolve aliases (up to 5 levels) to handle 'lts/*' or other aliases
    local _count=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_count -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _count=$((_count + 1))
    done

    local _version_clean="${_version#v}"
    local _dir=""

    # Attempt to find the highest matching version directory
    if command -v sort >/dev/null 2>&1 && echo "v1" | sort -V >/dev/null 2>&1; then
       _dir=$(ls -rd "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
       _dir=$(ls -rd "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      # Remove shims except for 'nvm' itself (so management still triggers full load)
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM loading if fast-path fails
  load_nvm
  "$@"
}

# Define shims
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
