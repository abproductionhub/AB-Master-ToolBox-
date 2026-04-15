# ⚡ Bolt: Fast-path NVM lazy loading
# This optimization prepends the default Node version to PATH immediately
# while deferring the heavy NVM initialization until 'nvm' is called.

_nvm_resolve_fast_path() {
  [ -z "$NVM_DIR" ] && export NVM_DIR="$HOME/.nvm"

  local version=""
  if [ -f "$NVM_DIR/alias/default" ]; then
    read -r version < "$NVM_DIR/alias/default"
  fi

  # Resolve up to 3 levels of aliases (e.g., default -> lts/* -> v20.x.x)
  local i=0
  while [ $i -lt 3 ] && [ -f "$NVM_DIR/alias/$version" ]; do
    read -r version < "$NVM_DIR/alias/$version"
    i=$((i + 1))
  done

  # Ensure version starts with 'v'
  case "$version" in
    v*) ;;
    "") return 1 ;;
    *) version="v$version" ;;
  esac

  local bin_path=""
  if [ -d "$NVM_DIR/versions/node/$version/bin" ]; then
    bin_path="$NVM_DIR/versions/node/$version/bin"
  else
    # Try partial match (e.g., v22 -> v22.22.1)
    local match
    match=$(ls "$NVM_DIR/versions/node" 2>/dev/null | grep "^$version" | sort -V 2>/dev/null | tail -n1)
    if [ -n "$match" ]; then
      bin_path="$NVM_DIR/versions/node/$match/bin"
    fi
  fi

  if [ -n "$bin_path" ]; then
    export PATH="$bin_path:$PATH"
    export NODE_VERSION_PATH="$bin_path"
    return 0
  fi
  return 1
}

load_nvm() {
  # Remove shims to prevent infinite loops
  unset -f nvm node npm npx yarn pnpm

  # Remove fast-path from PATH if it was added
  if [ -n "$NODE_VERSION_PATH" ]; then
    case ":$PATH:" in
      *":$NODE_VERSION_PATH:"*)
        # Safely remove the entry from PATH
        PATH=$(echo "$PATH" | sed -e "s#$NODE_VERSION_PATH:##g" -e "s#:$NODE_VERSION_PATH##g")
        export PATH
        ;;
    esac
    unset NODE_VERSION_PATH
  fi

  # Load real NVM
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
}

# Try fast-path resolution
if _nvm_resolve_fast_path; then
  # Fast-path succeeded: Only shim 'nvm'
  nvm() { load_nvm; nvm "$@"; }
else
  # Fast-path failed: Shim all commands as fallback
  nvm() { load_nvm; nvm "$@"; }
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
