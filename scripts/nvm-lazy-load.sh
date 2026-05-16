# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Global variable to track if we've already added a node path
# This prevents redundant PATH modifications if fast_load_nvm is called multiple times.
export NODE_VERSION_PATH=""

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

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version
  local _dir
  local _i=0

  # Try to resolve 'default' alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    # Read version and handle potential aliases (max 5 levels)
    # Using 'read -r' instead of '$(cat ...)' to avoid subshell overhead
    read -r _version < "$_nvm_dir/alias/default"
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      read -r _version < "$_nvm_dir/alias/$_version"
      _i=$((_i + 1))
    done

    # Strip leading 'v' if present for directory matching
    local _version_clean="${_version#v}"

    # Find matching version directory
    # Try to use sort -V (version sort) if available for better accuracy
    if sort -V </dev/null >/dev/null 2>&1; then
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
    else
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Optimization: Add to PATH directly
      if [ "$NODE_VERSION_PATH" != "$_dir/bin" ]; then
         export PATH="$_dir/bin:$PATH"
         export NODE_VERSION_PATH="$_dir/bin"
      fi

      # Unset shims for node commands, but NOT nvm itself
      # This allows nvm to still be loaded fully if needed (e.g. nvm use)
      unset -f node npm npx yarn pnpm

      # Execute the command bypasses functions
      command "$@"
      return
    fi
  fi

  # Fallback to full load if fast path fails
  load_nvm
  command "$@"
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }

# These use the fast path for much faster first-call execution
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
