# ⚡ Bolt: Lazy load NVM with a fast-path for the default Node version.
# This ensures instant shell startup AND instant first-call latency (~10ms)
# for the default Node version, while deferring the heavy NVM loading.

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

# --- Fast-path: Manually add default Node version to PATH ---
if [ -z "$NVM_DIR" ]; then
  export NVM_DIR="$HOME/.nvm"
fi

_nvm_fast_path_active=0

if [ -d "$NVM_DIR" ]; then
  # Try to resolve the 'default' alias to an actual version directory
  _nvm_alias="default"
  _nvm_version=""

  # Resolve aliases (up to 3 levels deep for things like lts/iron -> v20.x)
  for _ in 1 2 3; do
    if [ -f "$NVM_DIR/alias/$_nvm_alias" ]; then
      _nvm_version=$(cat "$NVM_DIR/alias/$_nvm_alias")
      case "$_nvm_version" in
        lts/*)
          _nvm_alias="$_nvm_version"
          ;;
        *)
          # Strip 'v' prefix if present for consistent matching
          _nvm_version="${_nvm_version#v}"
          break
          ;;
      esac
    else
      break
    fi
  done

  if [ -n "$_nvm_version" ]; then
    # Find the actual directory in versions/node/ (e.g., v22.22.1)
    # shellcheck disable=SC2012
    _nvm_path=$(ls "$NVM_DIR/versions/node/" 2>/dev/null | grep "^v$_nvm_version" | { sort -V 2>/dev/null || sort; } | tail -n 1)

    if [ -n "$_nvm_path" ]; then
      export PATH="$NVM_DIR/versions/node/$_nvm_path/bin:$PATH"
      _nvm_fast_path_active=1
    fi
  fi

  unset _nvm_alias _nvm_version _nvm_path
fi

# Define shims
# We always shim 'nvm' because it's the entry point to NVM management
nvm() { load_nvm; nvm "$@"; }

# We only shim node-related commands if the fast-path didn't find a default version.
# If the fast-path is active, we let the shell find them in the PATH for maximum speed.
if [ "$_nvm_fast_path_active" -eq 0 ]; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi

unset _nvm_fast_path_active
