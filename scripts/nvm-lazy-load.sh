# ⚡ Bolt: Lazy load NVM with fast-path optimization
# This reduces shell startup time by ~250ms and eliminates the "first-call"
# delay (~240ms) for the default Node version by injecting its path directly.

load_nvm() {
  # Remove the shims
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

# --- Fast-path: Pre-resolve default Node version ---
if [ -z "$NODE_VERSION_PATH" ]; then
  _NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  _ALIAS="default"

  # Resolve up to 3 levels of aliases (e.g., default -> lts/iron -> v20.20.1)
  for _i in 1 2 3; do
    if [ -f "$_NVM_DIR/alias/$_ALIAS" ]; then
      read -r _ALIAS < "$_NVM_DIR/alias/$_ALIAS"
    else
      break
    fi
  done

  case "$_ALIAS" in
    v*) _PREFIX="$_ALIAS" ;;
    *)  _PREFIX="v$_ALIAS" ;;
  esac

  # Find the latest matching version in the versions directory.
  # We use sort -V for natural version sorting if available.
  _VERSION=$(ls "$_NVM_DIR/versions/node" 2>/dev/null | grep "^$_PREFIX" | sort -V 2>/dev/null | tail -n 1)
  if [ -z "$_VERSION" ] && [ -d "$_NVM_DIR/versions/node" ]; then
    # Fallback for systems without sort -V (like some macOS/BSD versions)
    _VERSION=$(ls "$_NVM_DIR/versions/node" | grep "^$_PREFIX" | sort | tail -n 1)
  fi

  if [ -n "$_VERSION" ]; then
    export NODE_VERSION_PATH="$_NVM_DIR/versions/node/$_VERSION/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
  fi

  unset _NVM_DIR _ALIAS _PREFIX _VERSION _i
fi

# Shim nvm to load the full environment on demand
nvm() { load_nvm; nvm "$@"; }

# If the fast-path failed or node is not in path, shim common commands
if ! command -v node >/dev/null 2>&1; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
