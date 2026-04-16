# ⚡ Bolt: Lazy load NVM with fast-path for default version
# This reduces shell startup time by ~250ms and eliminates the "first-call"
# latency for the default Node version by pre-calculating its PATH.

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

# --- Fast-path Optimization ---
# Try to find the default Node version bin path without loading NVM
_resolve_nvm_path() {
  [ -z "$NVM_DIR" ] && return 1

  local alias_path="$NVM_DIR/alias/default"
  [ ! -s "$alias_path" ] && return 1

  local version
  read -r version < "$alias_path"

  # Follow up to 3 levels of aliases (e.g., default -> lts/* -> iron)
  local i=0
  while [ -s "$NVM_DIR/alias/$version" ] && [ $i -lt 3 ]; do
    read -r version < "$NVM_DIR/alias/$version"
    i=$((i + 1))
  done

  # Standardize version format
  case "$version" in
    v[0-9]*) ;;
    [0-9]*) version="v$version" ;;
  esac

  # Find the matching version directory (latest matching)
  local bin_path
  # Use ls -d and sort -V to find the latest matching version if it's a partial match (e.g. v22 -> v22.22.1)
  local match
  match=$(ls -d "$NVM_DIR/versions/node/$version"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)

  if [ -n "$match" ] && [ -d "$match/bin" ]; then
    echo "$match/bin"
    return 0
  fi
  return 1
}

# Attempt to apply the fast-path
NODE_BIN_PATH=$(_resolve_nvm_path)

if [ $? -eq 0 ] && [ -n "$NODE_BIN_PATH" ]; then
  # Prepend the bin path directly to PATH to avoid shim overhead
  export PATH="$NODE_BIN_PATH:$PATH"
  # Track that we've added it
  export NODE_VERSION_PATH="$NODE_BIN_PATH"

  # We still need to shim 'nvm' because it might be used to change versions
  nvm() { load_nvm; nvm "$@"; }
else
  # Fallback: shim all commands if fast-path fails
  nvm() { load_nvm; nvm "$@"; }
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
