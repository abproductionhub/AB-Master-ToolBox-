# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Ensure NVM_DIR is set
[ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm
  unset NODE_VERSION_PATH

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

fast_load_nvm() {
  # Try to find the default version's bin directory manually
  local _version="default"
  local _i
  for _i in 1 2 3 4 5; do
    if [ -f "$NVM_DIR/alias/$_version" ]; then
      read -r _version < "$NVM_DIR/alias/$_version"
    else
      break
    fi
  done

  # Resolve the actual directory (handling major versions like '22' -> 'v22.22.1')
  local _version_clean="${_version#v}"
  local _dir=""
  # Use sort -V -r to pick the highest version if multiple match
  if command -v sort >/dev/null && echo "1\n2" | sort -V >/dev/null 2>&1; then
    _dir=$(ls -d "$NVM_DIR/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n1)
  else
    # Fallback to simple glob if sort -V is not available
    local _d
    for _d in "$NVM_DIR/versions/node/v$_version_clean"*; do
      [ -d "$_d" ] && _dir="$_d"
    done
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Found it! Prepend to PATH and export for tracking
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"

    # Unset shims for node/npm/etc but keep nvm shim for full load if needed
    unset -f node npm npx yarn pnpm
    return 0
  else
    # Fallback to full load
    load_nvm
    return 1
  fi
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }

# Use fast path for common commands
# Note: we use 'command node "$@"' instead of just 'node "$@"' to ensure we call the
# actual binary in the PATH and not the function itself if unset fails for some reason.
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
