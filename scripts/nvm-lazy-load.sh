# ⚡ Bolt: Lazy load NVM with a fast-path for the default Node version
# This reduces shell startup time and ensures the first 'node' call is instant.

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

# --- Fast-path for default Node version ---
# We try to find the default version and add it to PATH immediately.
# This makes 'node', 'npm', etc. available instantly without loading NVM.
# 'nvm' itself remains shimmed to load the full environment when needed.

if [ -z "$NODE_VERSION_PATH" ]; then
  _NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  _NODE_VERSION="default"

  # Resolve default alias (up to 3 levels)
  for i in 1 2 3; do
    if [ -f "$_NVM_DIR/alias/$_NODE_VERSION" ]; then
      read -r _NODE_VERSION < "$_NVM_DIR/alias/$_NODE_VERSION"
    else
      break
    fi
  done

  # Normalize version prefix
  case "$_NODE_VERSION" in
    v*) ;;
    [0-9]*) _NODE_VERSION="v$_NODE_VERSION" ;;
  esac

  # Find the version directory
  _NODE_DIR=""
  if [ -d "$_NVM_DIR/versions/node/$_NODE_VERSION" ]; then
    _NODE_DIR="$_NVM_DIR/versions/node/$_NODE_VERSION"
  elif [ -d "$_NVM_DIR/versions/node" ]; then
    # Try to find best match for partial versions (e.g., v22 -> v22.x.y)
    _NODE_DIR=$(ls "$_NVM_DIR/versions/node/" 2>/dev/null | grep "^$_NODE_VERSION" | sort -V 2>/dev/null | tail -n1)
    if [ -n "$_NODE_DIR" ]; then
      _NODE_DIR="$_NVM_DIR/versions/node/$_NODE_DIR"
    fi
  fi

  if [ -d "$_NODE_DIR/bin" ]; then
    export NODE_VERSION_PATH="$_NODE_DIR/bin"
    # Prepend to PATH if not already there
    case ":$PATH:" in
      *":$NODE_VERSION_PATH:"*) ;;
      *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
    esac
  fi
  unset _NVM_DIR _NODE_VERSION _NODE_DIR
fi

# Shim for NVM command always loads the full environment
nvm() { load_nvm; nvm "$@"; }

# Shims for Node commands use the fast-path if available
node() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command node "$@"
  else
    load_nvm; node "$@"
  fi
}

npm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command npm "$@"
  else
    load_nvm; npm "$@"
  fi
}

npx() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command npx "$@"
  else
    load_nvm; npx "$@"
  fi
}

yarn() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command yarn "$@"
  else
    load_nvm; yarn "$@"
  fi
}

pnpm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command pnpm "$@"
  else
    load_nvm; pnpm "$@"
  fi
}
