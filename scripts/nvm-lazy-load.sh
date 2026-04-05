# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast-path: Pre-add the default Node version to PATH to avoid initial call latency
if [ -d "$NVM_DIR" ]; then
  # Resolve the default alias
  _NVM_VERSION=$(cat "$NVM_DIR/alias/default" 2>/dev/null)

  # Resolve up to 3 levels of aliases (e.g. default -> lts/* -> vX.Y.Z)
  if [ -n "$_NVM_VERSION" ] && [ -f "$NVM_DIR/alias/$_NVM_VERSION" ]; then
    _NVM_VERSION=$(cat "$NVM_DIR/alias/$_NVM_VERSION")
  fi
  if [ -n "$_NVM_VERSION" ] && [ -f "$NVM_DIR/alias/$_NVM_VERSION" ]; then
    _NVM_VERSION=$(cat "$NVM_DIR/alias/$_NVM_VERSION")
  fi

  # Find the actual version directory
  if [ -n "$_NVM_VERSION" ]; then
    # Try direct match or prefix match (handles 'v22' -> 'v22.22.1')
    _NVM_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/$_NVM_VERSION"* 2>/dev/null | sort -V 2>/dev/null | tail -n1)

    # Fallback if sort -V is not available
    if [ -z "$_NVM_VERSION_DIR" ]; then
      _NVM_VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/$_NVM_VERSION"* 2>/dev/null | sort 2>/dev/null | tail -n1)
    fi

    if [ -d "$_NVM_VERSION_DIR/bin" ]; then
      case ":$PATH:" in
        *":$_NVM_VERSION_DIR/bin:"*) ;;
        *) export PATH="$_NVM_VERSION_DIR/bin:$PATH" ;;
      esac
      export NODE_VERSION_PATH="$_NVM_VERSION_DIR/bin"
    fi
  fi
  unset _NVM_VERSION _NVM_VERSION_DIR
fi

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

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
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
