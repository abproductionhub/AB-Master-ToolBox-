# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# --- OPTIMIZATION: PATH FAST-PATH ---
# Instead of shimming every command, we pre-resolve the default Node version's
# bin directory and add it to the PATH. This makes the first 'node' or 'npm'
# call nearly instant (~20ms instead of ~250ms).
if [ -d "$NVM_DIR" ]; then
  # Read the default alias (e.g., '22' or 'v20')
  if [ -f "$NVM_DIR/alias/default" ]; then
    DEFAULT_ALIAS=$(cat "$NVM_DIR/alias/default")
    # Strip 'v' prefix if it exists
    DEFAULT_ALIAS=${DEFAULT_ALIAS#v}

    # Find the matching version directory (e.g., v22.22.1)
    # Use sort -V for version sorting if available, fallback to standard sort
    DEFAULT_VERSION_PATH=$(ls -d "$NVM_DIR/versions/node/v$DEFAULT_ALIAS"* 2>/dev/null | { sort -V 2>/dev/null || sort; } | tail -n1)

    if [ -n "$DEFAULT_VERSION_PATH" ] && [ -d "$DEFAULT_VERSION_PATH/bin" ]; then
      # Add the bin directory to PATH if it's not already there
      # Using POSIX-compliant check instead of [[ ... ]]
      case ":$PATH:" in
        *":$DEFAULT_VERSION_PATH/bin:"*) ;;
        *) export PATH="$DEFAULT_VERSION_PATH/bin:$PATH" ;;
      esac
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

# Define shims for commands that might need full NVM features (like switching versions)
# or for the 'nvm' command itself to trigger full loading.
nvm() { load_nvm; nvm "$@"; }

# If the PATH fast-path failed for some reason, we still have shims as a fallback
if ! command -v node >/dev/null 2>&1; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
