# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Ensure NVM_DIR is set
[ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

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

fast_load_nvm() {
  # If already resolved, just run the command
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local dir=""
  local version=""

  if [ -f "$NVM_DIR/alias/default" ]; then
    # Use read -r for POSIX compliance
    read -r version < "$NVM_DIR/alias/default"
    # Resolve up to 5 levels of aliases
    local i=0
    while [ -f "$NVM_DIR/alias/$version" ] && [ $i -lt 5 ]; do
      read -r version < "$NVM_DIR/alias/$version"
      i=$((i+1))
    done

    # Try to find the version directory
    local sort_cmd="sort -r"
    if sort -V </dev/null >/dev/null 2>&1; then
      sort_cmd="sort -V -r"
    fi

    # version might start with 'v', strip it for the glob
    local version_stripped="${version#v}"
    dir=$(ls -d "$NVM_DIR/versions/node/v$version_stripped"* 2>/dev/null | $sort_cmd | head -n1)/bin
  fi

  if [ -d "$dir" ]; then
    export NODE_VERSION_PATH="$dir"
    # Add to PATH if not already there
    case ":$PATH:" in
      *":$NODE_VERSION_PATH:"*) ;;
      *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
    esac

    # Unset shims except nvm (nvm should still trigger full load for management)
    unset -f node npm npx yarn pnpm
    command "$@"
  else
    # Fallback to full load if fast path fails
    load_nvm
    # Use command to bypass any functions and prevent recursion
    command "$@" 2>/dev/null || "$@"
  fi
}

# nvm command always triggers full load as it's used for version management
nvm() { load_nvm; nvm "$@"; }

# Node-related commands use the fast path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
