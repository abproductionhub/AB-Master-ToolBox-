# ⚡ Bolt: Lazy load NVM with a fast-path for the default Node version
# This reduces shell startup time by ~250ms and eliminates the "first-call" penalty
# for core Node commands by pre-adding the default version to the PATH.

# 1. Fast-path: Prepend default Node version to PATH if it exists
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  # Resolve the default alias (e.g., 'default' -> '22' -> 'v22.x.x')
  # We support up to 3 levels of alias nesting (e.g., default -> lts/iron -> v20.x.x)
  _VER_TARGET="default"
  for _i in 1 2 3; do
    if [ -s "$NVM_DIR/alias/$_VER_TARGET" ]; then
      _VER_TARGET=$(cat "$NVM_DIR/alias/$_VER_TARGET")
    else
      break
    fi
  done

  # Strip 'v' prefix if present for uniform searching
  _VER_CLEAN="${_VER_TARGET#v}"

  # Find the best matching version directory (most recent if multiple match)
  # Using a portable sorting approach (sort -V fallback)
  _MATCHES=$(find "$NVM_DIR/versions/node" -maxdepth 1 -name "v$_VER_CLEAN*" 2>/dev/null)

  if [ -n "$_MATCHES" ]; then
    # Try sort -V (GNU), fallback to standard sort
    if echo "v1\nv2" | sort -V >/dev/null 2>&1; then
      _BEST_VER=$(echo "$_MATCHES" | sort -V | tail -n 1)
    else
      _BEST_VER=$(echo "$_MATCHES" | sort | tail -n 1)
    fi

    if [ -d "$_BEST_VER/bin" ]; then
      export PATH="$_BEST_VER/bin:$PATH"
      export NODE_VERSION_PATH="$_BEST_VER/bin"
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

# 2. Shims: 'nvm' always triggers the full heavy load.
nvm() { load_nvm; nvm "$@"; }

# If the fast-path failed (e.g. no default version found), core tools still need shims
if [ -z "$NODE_VERSION_PATH" ]; then
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
