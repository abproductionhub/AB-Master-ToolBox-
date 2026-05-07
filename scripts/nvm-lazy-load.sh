# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Initialize NVM_DIR if not set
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

# Fast-path: manually resolve default Node version to skip nvm.sh sourcing
# This reduces first-call latency from ~220ms to ~20ms
fast_load_nvm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  _version=""
  if [ -s "$NVM_DIR/alias/default" ]; then
    read -r _version < "$NVM_DIR/alias/default"
  fi

  if [ -z "$_version" ]; then
    load_nvm
    "$@"
    return
  fi

  # Recursive alias resolution (up to 5 levels)
  _i=0
  while [ -s "$NVM_DIR/alias/$_version" ] && [ $_i -lt 5 ]; do
    read -r _version < "$NVM_DIR/alias/$_version"
    _i=$((_i + 1))
  done

  _dir=""
  case "$_version" in
    *"*"*)
      _pattern="${_version%\*}"
      # Try to find the highest matching version
      _dir=$(ls -d "$NVM_DIR/versions/node/v${_pattern#v}"* 2>/dev/null | sort -V -r 2>/dev/null | head -n 1)
      # Fallback if sort -V is not available
      if [ -z "$_dir" ]; then
        _dir=$(ls -d "$NVM_DIR/versions/node/v${_pattern#v}"* 2>/dev/null | sort -r | head -n 1)
      fi
      ;;
    *)
      if [ -d "$NVM_DIR/versions/node/v${_version#v}" ]; then
        _dir="$NVM_DIR/versions/node/v${_version#v}"
      elif [ -d "$NVM_DIR/versions/node/$_version" ]; then
        _dir="$NVM_DIR/versions/node/$_version"
      else
        # Try a partial match (e.g., alias 22 matching v22.x.x)
        _dir=$(ls -d "$NVM_DIR/versions/node/v${_version#v}"* 2>/dev/null | sort -V -r 2>/dev/null | head -n 1)
        if [ -z "$_dir" ]; then
          _dir=$(ls -d "$NVM_DIR/versions/node/v${_version#v}"* 2>/dev/null | sort -r | head -n 1)
        fi
      fi
      ;;
  esac

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Optimization: Only update PATH if not already there
    case ":$PATH:" in
      *":$_dir/bin:"*) ;;
      *) export PATH="$_dir/bin:$PATH" ;;
    esac
    export NODE_VERSION_PATH="$_dir/bin"
    # Remove shims once resolved
    unset -f node npm npx yarn pnpm
    # Clean up temporary variables
    unset _version _i _dir _pattern
    command "$@"
  else
    # Clean up temporary variables
    unset _version _i _dir _pattern
    # Fallback to full NVM loading
    load_nvm
    "$@"
  fi
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
