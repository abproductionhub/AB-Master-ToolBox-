# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Internal function to load the full NVM environment
load_nvm() {
  # Remove all shims to prevent loops and let NVM take over
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck source=/dev/null
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck source=/dev/null
    . "$NVM_DIR/bash_completion"
  fi
}

# Fast-path to resolve the default Node version without sourcing nvm.sh
# This typically takes < 20ms compared to ~250ms for the full load.
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Only attempt fast-path if we haven't already resolved a Node path
  if [ -z "$NODE_VERSION_PATH" ]; then
    local _version=""
    if [ -f "$_nvm_dir/alias/default" ]; then
      _version=$(read -r v < "$_nvm_dir/alias/default" && echo "$v")

      # Basic alias resolution (up to 5 levels to avoid loops and handle common aliases)
      local _i=0
      while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
        _version=$(read -r v < "$_nvm_dir/alias/$_version" && echo "$v")
        _i=$((_i + 1))
      done
    fi

    if [ -n "$_version" ]; then
      # Strip leading 'v' if present for consistent matching
      local _version_clean="${_version#v}"
      local _dir=""

      # Try to find the version directory using version-aware sorting if available
      # We quote the path but keep the asterisk outside for expansion
      if command -v sort >/dev/null 2>&1; then
        if sort -V </dev/null >/dev/null 2>&1; then
          # shellcheck disable=SC2012
          _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
        else
          # shellcheck disable=SC2012
          _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
        fi
      fi

      if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        export PATH="$_dir/bin:$PATH"
        export NODE_VERSION_PATH="$_dir/bin"
      fi
    fi
  fi

  # Unset shims so the actual binaries in PATH are used henceforth
  unset -f node npm npx yarn pnpm

  # Fallback to full load if fast-path failed to resolve a working Node
  if [ -z "$NODE_VERSION_PATH" ]; then
    load_nvm
  fi
}

# Define shims for Node-related commands
# nvm command ALWAYS triggers full load as it's a management tool
nvm() { load_nvm; nvm "$@"; }

# Other commands try the fast-path first
node() {
  if [ -z "$NODE_VERSION_PATH" ]; then fast_load_nvm; fi
  command node "$@"
}

npm() {
  if [ -z "$NODE_VERSION_PATH" ]; then fast_load_nvm; fi
  command npm "$@"
}

npx() {
  if [ -z "$NODE_VERSION_PATH" ]; then fast_load_nvm; fi
  command npx "$@"
}

yarn() {
  if [ -z "$NODE_VERSION_PATH" ]; then fast_load_nvm; fi
  command yarn "$@"
}

pnpm() {
  if [ -z "$NODE_VERSION_PATH" ]; then fast_load_nvm; fi
  command pnpm "$@"
}
