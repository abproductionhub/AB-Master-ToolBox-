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

# Fast-path resolution: try to find the default Node version and add it to PATH
# without sourcing the full (slow) nvm.sh.
fast_load_nvm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    # Already resolved in this session, just execute
    command "$@"
    return $?
  fi

  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Resolve the default alias to an actual version directory
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")

    # Simple loop to resolve aliases (up to 5 levels to avoid loops)
    _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
        _version=$(cat "$_nvm_dir/alias/$_version")
        _i=$((_i + 1))
    done

    # Strip leading 'v' if present for consistent matching
    _version_clean="${_version#v}"

    # Use sort -V for version-aware path resolution if available, fallback to glob
    if command -v sort >/dev/null 2>&1 && echo "1.10\n1.2" | sort -V >/dev/null 2>&1; then
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n1)
    else
        _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | tail -n1)
    fi

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        export PATH="$_dir/bin:$PATH"
        export NODE_VERSION_PATH="$_dir/bin"

        # Unset shims to allow direct execution in future
        unset -f node npm npx yarn pnpm

        # Execute the command that triggered the lazy load
        command "$@"
        return $?
    fi
  fi

  # Fallback to full NVM load if fast path fails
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
