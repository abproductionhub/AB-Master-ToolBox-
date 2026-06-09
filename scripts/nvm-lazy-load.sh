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

fast_load_nvm() {
  # Try a fast-path resolution of the default node version to avoid the ~250ms overhead
  # of sourcing nvm.sh on the first command.
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -f "$_nvm_dir/alias/default" ]; then
    local _version=$(cat "$_nvm_dir/alias/default")
    # Resolve nested aliases (up to 5 levels for safety)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Remove leading 'v' if present for directory matching
    local _version_clean="${_version#v}"

    # Check for 'sort -V' support for version-aware path resolution
    local _sort_cmd="sort -r"
    if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    fi

    # Find the matching version directory, picking the latest if multiple matches
    local _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      # Success! Prepend to PATH and mark as resolved
      export NODE_VERSION_PATH="$_dir/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Remove shims so they don't interfere with subsequent calls
      unset -f node npm npx yarn pnpm

      # Source bash completion if it exists (adds ~20ms but worth it for DX)
      if [ -s "$_nvm_dir/bash_completion" ]; then
        . "$_nvm_dir/bash_completion"
      fi

      # Execute the actual command
      command "$@"
      return $?
    fi
  fi

  # Fallback to full load if fast-path fails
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
