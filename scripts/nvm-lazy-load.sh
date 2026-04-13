# ⚡ Bolt: Fast-path NVM resolution to minimize "first-call" overhead
# This resolves the default Node version and prepends it to PATH immediately,
# avoiding the heavy NVM initialization until 'nvm' command is used.

load_nvm() {
  # Remove all shims to allow NVM to take over
  unset -f nvm node npm npx yarn pnpm 2>/dev/null

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    # shellcheck source=/dev/null
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    # shellcheck source=/dev/null
    . "$NVM_DIR/bash_completion"
  fi
}

# Fast-path: manually resolve the default Node version to avoid NVM overhead
if [ -z "$NODE_VERSION_PATH" ] && [ -s "$NVM_DIR/alias/default" ]; then
  # Read default alias (e.g., "22", "v22.22.1", or "lts/iron")
  read -r ALIAS_VAL < "$NVM_DIR/alias/default"

  # Recursively resolve aliases (up to 3 levels)
  for i in 1 2 3; do
    if [ -s "$NVM_DIR/alias/$ALIAS_VAL" ]; then
      read -r ALIAS_VAL < "$NVM_DIR/alias/$ALIAS_VAL"
    else
      break
    fi
  done

  # Resolve to the actual version directory
  VERSION_DIR=""
  case "$ALIAS_VAL" in
    v*)
      [ -d "$NVM_DIR/versions/node/$ALIAS_VAL" ] && VERSION_DIR="$NVM_DIR/versions/node/$ALIAS_VAL"
      ;;
    *)
      # Find the latest matching version (e.g., alias "22" -> "v22.22.1")
      # We use 'ls' and 'sort -V' for natural version sorting
      VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$ALIAS_VAL"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)
      # Fallback if sort -V is not available
      [ -z "$VERSION_DIR" ] && VERSION_DIR=$(ls -d "$NVM_DIR/versions/node/v$ALIAS_VAL"* 2>/dev/null | tail -n 1)
      ;;
  esac

  if [ -n "$VERSION_DIR" ] && [ -d "$VERSION_DIR/bin" ]; then
    export NODE_VERSION_PATH="$VERSION_DIR/bin"
    # Prepend to PATH if not already there
    case ":$PATH:" in
      *":$NODE_VERSION_PATH:"*) ;;
      *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
    esac
  fi
fi

# Shim 'nvm' as it always needs the full environment
nvm() { load_nvm; nvm "$@"; }

# If fast-path succeeded, we don't shim core commands to avoid "first-call" latency.
# If fast-path failed, we shim them as fallbacks.
if [ -z "$NODE_VERSION_PATH" ]; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
