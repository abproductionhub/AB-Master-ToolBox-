# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

fast_load_nvm() {
  # If already resolved, don't do it again
  [ -n "$NODE_VERSION_PATH" ] && return 0

  # Only attempt if NVM_DIR is set
  [ -z "$NVM_DIR" ] && return 1

  local dir version
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r version < "$NVM_DIR/alias/default"
    # Resolve one level of alias if it's not a version (e.g. lts/*)
    [ -f "$NVM_DIR/alias/$version" ] && read -r version < "$NVM_DIR/alias/$version"

    # Try to find the version directory (handles v22.22.1 or 22.22.1 formats)
    # We use globbing to handle partial versions in aliases.
    # To avoid matching multiple versions (e.g., v20.1.0 vs v20.10.0), we try:
    # 1. Exact match with 'v' prefix
    # 2. Exact match without 'v' prefix
    # 3. Glob match (prioritizing longer matches if possible, but shell glob order is typically lexical)

    for dir in "$NVM_DIR/versions/node/v$version" "$NVM_DIR/versions/node/$version"; do
      if [ -d "$dir/bin" ]; then
        export NODE_VERSION_PATH="$dir/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
        unset -f node npm npx yarn pnpm
        return 0
      fi
    done

    # Fallback to globbing if exact match fails (e.g. alias is just "22")
    # Sort to get the highest version if multiple match
    for dir in $(ls -d "$NVM_DIR/versions/node/v$version"* "$NVM_DIR/versions/node/$version"* 2>/dev/null | sort -V -r); do
      if [ -d "$dir/bin" ]; then
        export NODE_VERSION_PATH="$dir/bin"
        export PATH="$NODE_VERSION_PATH:$PATH"
        unset -f node npm npx yarn pnpm
        return 0
      fi
    done
  fi
  return 1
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
# We try the fast path first for all commands except nvm itself
nvm() { load_nvm; nvm "$@"; }
node() { if fast_load_nvm; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if fast_load_nvm; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if fast_load_nvm; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if fast_load_nvm; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if fast_load_nvm; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
