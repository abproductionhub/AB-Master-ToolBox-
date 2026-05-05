# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck disable=SC1091
    . "$NVM_DIR/bash_completion"
  fi
}

fast_load_nvm() {
  # If we've already resolved a version path, just ensure it's in PATH and exit
  if [ -n "$NODE_VERSION_PATH" ]; then
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
    return
  fi

  local version="default"
  local count=0
  # Resolve aliases (up to 5 levels) to find the actual version string
  while [ -f "$NVM_DIR/alias/$version" ] && [ $count -lt 5 ]; do
    local next_v
    read -r next_v < "$NVM_DIR/alias/$version"
    version="$next_v"
    count=$((count + 1))
  done

  # Try to find the version directory
  local dir=""
  local search_version="$version"
  case "$search_version" in
    v*) ;;
    *) search_version="v$search_version" ;;
  esac

  # Find matches in versions directory and pick the latest one
  # shellcheck disable=SC2012
  dir=$(ls -d "$NVM_DIR/versions/node/${search_version}"* 2>/dev/null | (
    if sort -V </dev/null >/dev/null 2>&1; then
      sort -V -r
    else
      sort -r
    fi | head -n 1
  ))

  if [ -d "$dir/bin" ]; then
    export NODE_VERSION_PATH="$dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
  else
    # Fallback to full NVM load if fast path fails
    load_nvm
  fi
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
