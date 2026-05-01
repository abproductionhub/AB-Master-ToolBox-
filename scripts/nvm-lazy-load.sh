# ⚡ Bolt: Lazy load NVM with fast-path for first-call performance
# This reduces shell startup time and minimizes first-call latency by
# avoiding sourcing the full nvm.sh when possible.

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
  # If already fast-loaded or fully loaded, nothing to do
  if [ -n "$NODE_VERSION_PATH" ]; then
    return 0
  fi

  # Ensure NVM_DIR is set
  if [ -z "$NVM_DIR" ]; then
    export NVM_DIR="$HOME/.nvm"
  fi

  local version=""
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r version < "$NVM_DIR/alias/default"
  fi

  if [ -z "$version" ]; then
    return 1
  fi

  # Resolve simple aliases (up to 2 levels)
  if [ -f "$NVM_DIR/alias/$version" ]; then
    read -r version < "$NVM_DIR/alias/$version"
  fi
  if [ -f "$NVM_DIR/alias/$version" ]; then
    read -r version < "$NVM_DIR/alias/$version"
  fi

  # Remove leading 'v'
  version=${version#v}

  local dir=""
  # Try exact match first
  if [ -d "$NVM_DIR/versions/node/v$version/bin" ]; then
    dir="$NVM_DIR/versions/node/v$version/bin"
  else
    # Match highest version starting with the prefix
    # Use sort -V if available for correct version sorting
    if sort -V </dev/null >/dev/null 2>&1; then
      dir=$(ls -d "$NVM_DIR/versions/node/v$version"* 2>/dev/null | sort -V | tail -n1)
    else
      dir=$(ls -d "$NVM_DIR/versions/node/v$version"* 2>/dev/null | sort -r | head -n1)
    fi

    if [ -d "$dir/bin" ]; then
      dir="$dir/bin"
    else
      dir=""
    fi
  fi

  if [ -d "$dir" ]; then
    export PATH="$dir:$PATH"
    export NODE_VERSION_PATH="$dir"
    # Unset shims (except nvm itself, which should always trigger full load)
    unset -f node npm npx yarn pnpm
    return 0
  fi

  return 1
}

# nvm command always triggers full load to ensure all features work
nvm() {
  load_nvm
  nvm "$@"
}

# Node-related commands try fast-path first to minimize latency
node() {
  if fast_load_nvm; then
    command node "$@"
  else
    load_nvm
    node "$@"
  fi
}

npm() {
  if fast_load_nvm; then
    command npm "$@"
  else
    load_nvm
    npm "$@"
  fi
}

npx() {
  if fast_load_nvm; then
    command npx "$@"
  else
    load_nvm
    npx "$@"
  fi
}

yarn() {
  if fast_load_nvm; then
    command yarn "$@"
  else
    load_nvm
    yarn "$@"
  fi
}

pnpm() {
  if fast_load_nvm; then
    command pnpm "$@"
  else
    load_nvm
    pnpm "$@"
  fi
}
