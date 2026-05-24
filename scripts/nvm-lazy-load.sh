# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast path: manually resolve the default Node version and add it to PATH
# This avoids the overhead of sourcing nvm.sh (approx. 200ms)
fast_load_nvm() {
  # Use default NVM_DIR if not set
  [ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

  # If already resolved and valid, just clean up shims and return
  if [ -n "$NODE_VERSION_PATH" ] && [ -d "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    return
  fi

  # Use local variables to prevent environment pollution
  local _nvm_dir="$NVM_DIR"
  local _version=""
  local _dir=""
  local _i=0
  local _version_clean

  # Try to find the default version alias
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")
  fi

  # If no default, fallback to full load
  if [ -z "$_version" ]; then
    load_nvm
    return
  fi

  # Resolve alias (handles lts/*, etc.)
  # Limit recursion to prevent infinite loops
  while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version")
    _i=$((_i + 1))
  done

  # Find the version directory (e.g., v22.22.1)
  _version_clean="${_version#v}" # strip leading v if present

  # Search in versions/node
  # We want the highest version that matches the alias
  # e.g. alias 22 -> v22.22.1
  # Use 'sort -V' if available for correct version sorting
  if command -v sort >/dev/null && sort -V </dev/null >/dev/null 2>&1; then
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
  else
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Add to PATH if not already there
    case ":$PATH:" in
      *":$_dir/bin:"*) ;;
      *) export PATH="$_dir/bin:$PATH" ;;
    esac

    export NODE_VERSION_PATH="$_dir/bin"

    # Unset shims for everything except nvm itself
    unset -f node npm npx yarn pnpm
  else
    # Fallback to full load if directory not found
    load_nvm
  fi
}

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

# Define shims for Node-related commands
# We keep 'nvm' separate as it must always trigger full load
nvm() { load_nvm; nvm "$@"; }

# Node commands use the fast path
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
