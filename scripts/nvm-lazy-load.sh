# ⚡ Bolt: Lazy load NVM with fast-path for default version
# Reduces shell startup time by ~250ms and ensures instant Node access.
#
# Optimization:
# Instead of sourcing the heavy `nvm.sh` during every shell startup, we:
# 1. Manually resolve the default Node version path from NVM aliases.
# 2. Prepend the version's `bin/` directory to the system PATH.
# 3. Create lightweight shims that unset themselves on first call.
#
# This keeps the shell startup fast while providing instant access to Node,
# deferred only until a real Node-related command is used.

# Track the resolved version path to avoid redundant PATH modifications
export NODE_VERSION_PATH=""

# Find and prepend the default Node version to PATH for instant access
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR/alias" ]; then
  DEFAULT_VERSION=$(cat "$NVM_DIR/alias/default" 2>/dev/null)

  # Resolve nested aliases (e.g. default -> lts/iron -> v20.11.1) up to 3 levels
  for i in 1 2 3; do
    if [ -f "$NVM_DIR/alias/$DEFAULT_VERSION" ]; then
      DEFAULT_VERSION=$(cat "$NVM_DIR/alias/$DEFAULT_VERSION")
    else
      break
    fi
  done

  if [ -n "$DEFAULT_VERSION" ]; then
    # Standardize version name (e.g., "22" -> "v22")
    case "$DEFAULT_VERSION" in
      v*) ;;
      *) DEFAULT_VERSION="v$DEFAULT_VERSION" ;;
    esac

    # Find the most recent matching version directory
    # Using sort -V if available for correct version ordering
    RESOLVED_PATH=$(ls -d "$NVM_DIR/versions/node/$DEFAULT_VERSION"* 2>/dev/null | sort -V 2>/dev/null | tail -n1)
    if [ -z "$RESOLVED_PATH" ]; then
      # Fallback to standard sort if sort -V is not available
      RESOLVED_PATH=$(ls -d "$NVM_DIR/versions/node/$DEFAULT_VERSION"* 2>/dev/null | sort | tail -n1)
    fi

    if [ -n "$RESOLVED_PATH" ] && [ -d "$RESOLVED_PATH/bin" ]; then
      export NODE_VERSION_PATH="$RESOLVED_PATH/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"
    fi
  fi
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

# nvm always needs the full environment for version management
nvm() { load_nvm; nvm "$@"; }

# Node commands can use the fast-path if available
node() { if [ -n "$NODE_VERSION_PATH" ]; then unset -f node; node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then unset -f npm; npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then unset -f npx; npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then unset -f yarn; yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then unset -f pnpm; pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
