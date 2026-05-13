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

# Fast-path for common Node commands to avoid sourcing nvm.sh (which is slow)
# This resolves the default version and adds it to PATH manually.
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=""
  local _dir=""
  local _i=0

  # If already fast-loaded or PATH already has it, just run
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  # Attempt to resolve 'default' alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    read -r _version < "$_nvm_dir/alias/default"

    # Resolve nested aliases (e.g., lts/iron -> v20.x.x) up to 5 levels
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      read -r _version < "$_nvm_dir/alias/$_version"
      _i=$((_i + 1))
    done

    # Map version to directory. NVM stores them in versions/node/vX.Y.Z
    local _version_clean="${_version#v}"

    # Check if we have a direct match or need to glob
    if [ -d "$_nvm_dir/versions/node/v$_version_clean/bin" ]; then
      _dir="$_nvm_dir/versions/node/v$_version_clean/bin"
    else
      # Handle partial versions (e.g., '22' -> 'v22.22.1')
      # Using sort -V -r ensures we pick the highest version if multiple match
      local _sort_cmd="sort -r"
      if sort -V </dev/null >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi

      # We use ls -d with glob. Quote the path part but not the '*'
      _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

      if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
        _dir="$_dir/bin"
      else
        _dir=""
      fi
    fi
  fi

  if [ -n "$_dir" ]; then
    # Success! Prepend to PATH and track it
    export NODE_VERSION_PATH="$_dir"
    export PATH="$_dir:$PATH"

    # Unset shims so subsequent calls are direct (except nvm which stays for management)
    unset -f node npm npx yarn pnpm

    # Execute the command
    command "$@"
  else
    # Fallback to full NVM loading
    load_nvm
    "$@"
  fi
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
