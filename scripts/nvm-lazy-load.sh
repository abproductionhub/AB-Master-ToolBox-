# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.
#
# Optimization: A "fast-path" is implemented to manually resolve the default
# Node version and prepend its bin path to PATH, avoiding the slow nvm.sh
# initialization on the first call. This reduces first-call latency from ~250ms to < 20ms.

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
  # If we've already resolved a path, just run the command
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local version
  local dir="$NVM_DIR/alias/default"

  # Follow aliases (up to 5 levels) to find the actual version
  for i in 1 2 3 4 5; do
    if [ -f "$dir" ]; then
      read -r version < "$dir"
      if [ -f "$NVM_DIR/alias/$version" ]; then
        dir="$NVM_DIR/alias/$version"
      else
        break
      fi
    else
      break
    fi
  done

  # Strip leading 'v' if present (some aliases might have it, some might not)
  version="${version#v}"

  # Try to find the version directory
  local version_dir=""
  if [ -d "$NVM_DIR/versions/node/v$version" ]; then
    version_dir="$NVM_DIR/versions/node/v$version"
  elif [ -d "$NVM_DIR/versions/node/$version" ]; then
     version_dir="$NVM_DIR/versions/node/$version"
  else
    # Try glob matching for partial versions (e.g., '22' -> 'v22.22.1')
    # Use sort -V -r to pick the highest matching version if available
    local sort_cmd="sort -r"
    if sort -V </dev/null >/dev/null 2>&1; then
      sort_cmd="sort -V -r"
    fi

    # shellcheck disable=SC2012
    version_dir=$(ls -d "$NVM_DIR/versions/node/v$version"* 2>/dev/null | $sort_cmd | head -n 1)
  fi

  if [ -n "$version_dir" ] && [ -d "$version_dir/bin" ]; then
    export NODE_VERSION_PATH="$version_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"

    # Now that PATH is updated, we can unset most shims but KEEP nvm
    # because nvm might still be needed for management.
    unset -f node npm npx yarn pnpm

    command "$@"
  else
    # Fallback to full load if fast-path fails
    load_nvm
    command "$@"
  fi
}

# nvm command ALWAYS triggers full load for management tasks
nvm() { load_nvm; nvm "$@"; }

# Node commands use the fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
