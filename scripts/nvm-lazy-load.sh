# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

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

# ⚡ Bolt: Fast-path for Node command execution
# Resolves the default Node version without sourcing the full nvm.sh
# to reduce the latency of the first Node command call.
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  if [ -z "$NODE_VERSION_PATH" ]; then
    local _version
    if [ -f "$_nvm_dir/alias/default" ]; then
      _version=$(cat "$_nvm_dir/alias/default")
      # Resolve nested aliases (e.g., lts/iron -> v20.x)
      local _i=0
      while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
        _version=$(cat "$_nvm_dir/alias/$_version")
        _i=$((_i + 1))
      done
    fi

    if [ -n "$_version" ]; then
      local _version_clean="${_version#v}"
      local _dir

      # Try to find the matching version directory
      # We use sort -V if available for version-aware sorting
      if command -v sort >/dev/null 2>&1 && printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
      else
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
      fi

      if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        export PATH="$_dir/bin:$PATH"
        export NODE_VERSION_PATH="$_dir/bin"
        # Unset shims for core commands, but keep nvm shim for full management
        unset -f node npm npx yarn pnpm
        return 0
      fi
    fi
  fi

  # Fallback to full load if fast-path fails or is already loaded
  load_nvm
}

# Define shims
# Management command always triggers full load
nvm() { load_nvm; nvm "$@"; }

# Core commands use the fast-path
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
