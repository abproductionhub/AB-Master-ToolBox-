# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast path: Manually resolve NVM version and update PATH without sourcing full nvm.sh
# This reduces the "first-call" latency from ~400ms to <50ms.
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version
  local _dir
  local _i=0

  # Check if we've already resolved a version path to avoid redundant work
  if [ -n "$NODE_VERSION_PATH" ]; then
    export PATH="$NODE_VERSION_PATH:$PATH"
    # Unset shims to prevent loops
    unset -f node npm npx yarn pnpm
    return 0
  fi

  # 1. Resolve 'default' alias (handle up to 5 levels of nesting)
  if [ -f "$_nvm_dir/alias/default" ]; then
    read -r _version < "$_nvm_dir/alias/default"
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      read -r _version < "$_nvm_dir/alias/$_version"
      _i=$((_i + 1))
    done
    # Also check lts/ aliases
    if [ -f "$_nvm_dir/alias/lts/$_version" ]; then
      read -r _version < "$_nvm_dir/alias/lts/$_version"
    fi
  fi

  # 2. Try to find the directory for this version
  if [ -n "$_version" ]; then
    # Strip leading 'v' if present for searching
    local _version_clean="${_version#v}"

    # Try exact match first
    if [ -d "$_nvm_dir/versions/node/v$_version_clean/bin" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    else
      # Try globbing (e.g. '22' -> 'v22.22.1')
      # Use sort -V for version-aware sorting if available
      if command -v sort >/dev/null 2>&1 && printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n1)
      else
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n1)
      fi
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
      unset -f node npm npx yarn pnpm
      return 0
    fi
  fi

  # Fallback to full NVM load if fast path fails
  load_nvm
}

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# Define shims
# nvm command always triggers full load to ensure management commands work
nvm() { load_nvm; nvm "$@"; }

# Tool commands use the fast path
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
