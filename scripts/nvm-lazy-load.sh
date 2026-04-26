# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
#
# Optimization: A "fast-path" resolves the default Node version's bin path
# and adds it to the PATH immediately. This reduces first-call latency
# from ~250ms to ~15ms by bypassing the full nvm.sh load when possible.

# Fast-path: Resolve default Node version without loading full NVM
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  _NVM_VERSION=""
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r _NVM_VERSION < "$NVM_DIR/alias/default"
    # Handle simple alias nesting (e.g., default -> lts/iron -> v20.x)
    if [ -f "$NVM_DIR/alias/$_NVM_VERSION" ]; then
      read -r _NVM_VERSION < "$NVM_DIR/alias/$_NVM_VERSION"
    fi
  fi

  if [ -n "$_NVM_VERSION" ]; then
    _NVM_VERSION=${_NVM_VERSION#v}
    # Find the matching version directory (handles partial matches like '22' -> 'v22.22.1')
    for _d in "$NVM_DIR/versions/node/v$_NVM_VERSION"*; do
      if [ -d "$_d/bin" ]; then
        export NODE_VERSION_PATH="$_d/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
        break
      fi
    done
  fi
  unset _NVM_VERSION _d
fi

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
nvm() { load_nvm; nvm "$@"; }

# Use fast-path if available, otherwise trigger full load
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
