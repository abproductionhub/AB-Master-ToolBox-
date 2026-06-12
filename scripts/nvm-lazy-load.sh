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

# ⚡ Bolt: Fast-path for common commands
# This avoids full NVM initialization (~250ms) by manually resolving
# the default Node version and updating PATH for the first call.
fast_load_nvm() {
  # Skip if already resolved to prevent redundant work
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""

  # Resolve default alias (follow up to 5 levels of nested aliases)
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done
  fi

  if [ -n "$_version" ]; then
    # Clean version string (remove leading 'v')
    local _version_clean="${_version#v}"
    local _dir=""

    # Try exact match or glob expansion (highest version first)
    if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean"
    elif [ -n "$_version_clean" ]; then
      # Check if sort -V is supported for proper version sorting
      local _sort_cmd="sort -r"
      if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi

      # Find matching version directory
      for d in "$_nvm_dir/versions/node/v$_version_clean"*; do
        if [ -d "$d" ]; then
          _dir=$(printf "%s\n%s" "$_dir" "$d" | $_sort_cmd | head -n1)
        fi
      done
    fi

    # If we found a valid bin directory, prepend it to PATH
    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      export NODE_VERSION_PATH="$_dir/bin"

      # Unset shims for commands that are now in PATH
      unset -f node npm npx yarn pnpm

      # Load bash completion if it exists (ensures shell integration)
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Execute the actual command via 'command' to bypass any remaining shims
      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast-path fails
  load_nvm
  # Use 'command' to bypass shims in case they weren't fully unset or we are in a subshell
  command "$@"
}

# Define shims for Node-related commands
# Management command always triggers full load
nvm() { load_nvm; nvm "$@"; }

# Common commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
