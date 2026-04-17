# ⚡ Bolt: Lazy load NVM with a fast-path for the default Node version.
# This reduces shell startup time and eliminates the ~250ms "first-call"
# penalty for common Node commands by directly injecting the default bin path.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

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

# --- Fast-path Optimization ---
# Try to resolve the default Node version and add it to PATH immediately.
# This avoids shimming 'node', 'npm', etc., and avoids the slow 'nvm.sh' load.
if [ -n "$NVM_DIR" ]; then
  # Use a subshell to avoid polluting the environment with temp variables
  NODE_VERSION_PATH=$(
    if [ -s "$NVM_DIR/alias/default" ]; then
      read -r ALIAS < "$NVM_DIR/alias/default"
      # Resolve up to 3 levels of aliases (e.g., default -> lts/iron -> v20.20.1)
      for i in 1 2 3; do
        if [ -f "$NVM_DIR/alias/$ALIAS" ]; then
          read -r ALIAS < "$NVM_DIR/alias/$ALIAS"
        fi
      done

      case $ALIAS in
        v*) ;;
        *) ALIAS="v$ALIAS" ;;
      esac

      # Find the latest matching version
      V_DIR=$(ls -d "$NVM_DIR/versions/node/${ALIAS}"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)
      if [ -z "$V_DIR" ]; then
        V_DIR=$(ls -d "$NVM_DIR/versions/node/${ALIAS}"* 2>/dev/null | sort 2>/dev/null | tail -n 1)
      fi

      if [ -d "$V_DIR/bin" ]; then
        echo "$V_DIR/bin"
      fi
    fi
  )

  if [ -n "$NODE_VERSION_PATH" ]; then
    # Add to PATH if not already there
    case ":$PATH:" in
      *":$NODE_VERSION_PATH:"*) ;;
      *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
    esac
  else
    # Fallback: if we couldn't resolve the default, shim everything as before
    node() { load_nvm; node "$@"; }
    npm() { load_nvm; npm "$@"; }
    npx() { load_nvm; npx "$@"; }
    yarn() { load_nvm; yarn "$@"; }
    pnpm() { load_nvm; pnpm "$@"; }
  fi
fi

# Always shim 'nvm' because it's used for management and is not in PATH
nvm() { load_nvm; nvm "$@"; }
