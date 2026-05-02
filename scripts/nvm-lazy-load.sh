# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast-path: Resolve the default Node version manually to avoid the ~200ms+ overhead of sourcing nvm.sh
# We only do this for the first command execution.
fast_load_nvm() {
  # If we've already set the path, don't do it again
  [ -n "$NODE_VERSION_PATH" ] && return

  local version dir match
  if [ -s "$NVM_DIR/alias/default" ]; then
    read -r version < "$NVM_DIR/alias/default"

    # Simple alias resolution (up to 2 levels)
    if [ -s "$NVM_DIR/alias/$version" ]; then
      read -r version < "$NVM_DIR/alias/$version"
    fi

    # Handle 'v' prefix
    case "$version" in
      v*) version="${version#v}" ;;
    esac

    # Find the best match in versions directory
    # We use sort -V to handle version numbers correctly if available
    if sort -V </dev/null 2>/dev/null; then
       match=$(ls -d "$NVM_DIR/versions/node/v$version"* 2>/dev/null | sort -V -r | head -n 1)
    else
       match=$(ls -d "$NVM_DIR/versions/node/v$version"* 2>/dev/null | sort -r | head -n 1)
    fi

    if [ -d "$match/bin" ]; then
      export NODE_VERSION_PATH="$match/bin"
      export PATH="$NODE_VERSION_PATH:$PATH"

      # Unset shims to avoid overhead on subsequent calls in this session
      unset -f node npm npx yarn pnpm
      return 0
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  load_nvm
}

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
# nvm command always triggers full load as it's used for management
nvm() { load_nvm; nvm "$@"; }

# Other commands use the fast-path
node() { fast_load_nvm; command node "$@"; }
npm() { fast_load_nvm; command npm "$@"; }
npx() { fast_load_nvm; command npx "$@"; }
yarn() { fast_load_nvm; command yarn "$@"; }
pnpm() { fast_load_nvm; command pnpm "$@"; }
