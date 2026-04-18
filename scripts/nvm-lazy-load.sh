# ⚡ Bolt: Lazy load NVM with fast-path for the default Node version
# This reduces shell startup time and eliminates the "first-call" latency
# by prepending the default Node bin directory to the PATH immediately.
# The full NVM environment is only loaded when 'nvm' is explicitly called.

load_nvm() {
  # Remove all shims to avoid recursion and allow NVM to take over
  unset -f nvm node npm npx yarn pnpm

  # Load the full NVM environment
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# --- Fast-path Optimization ---
# Attempt to resolve the default Node version and add it to PATH directly.
if [ -z "$NODE_VERSION_PATH" ] && [ -d "$NVM_DIR" ]; then
  # 1. Resolve 'default' alias (handling up to 3 levels of nesting like lts/*)
  curr_alias="default"
  for i in 1 2 3; do
    alias_file="$NVM_DIR/alias/$curr_alias"
    if [ -f "$alias_file" ]; then
      read -r curr_alias < "$alias_file"
    else
      break
    fi
  done

  # 2. Match the alias to an installed version directory
  # If it doesn't start with 'v', try to find the latest matching 'vX.X.X' directory
  case "$curr_alias" in
    v*) resolved_version="$curr_alias" ;;
    *)  resolved_version=$(ls "$NVM_DIR/versions/node/" 2>/dev/null | grep "^v${curr_alias}" | sort -V 2>/dev/null | tail -n 1) ;;
  esac

  # 3. If a version was found, inject its bin directory into PATH
  if [ -n "$resolved_version" ]; then
    NODE_BIN="$NVM_DIR/versions/node/$resolved_version/bin"
    if [ -d "$NODE_BIN" ]; then
      export NODE_VERSION_PATH="$NODE_BIN"
      export PATH="$NODE_VERSION_PATH:$PATH"
    fi
  fi
fi

# --- Shims ---
if [ -n "$NODE_VERSION_PATH" ]; then
  # Fast-path succeeded: Only shim 'nvm'.
  # node, npm, etc. are already in PATH and will run at native speed.
  nvm() { load_nvm; nvm "$@"; }
else
  # Fallback: Shim everything if fast-path failed.
  nvm() { load_nvm; nvm "$@"; }
  node() { load_nvm; node "$@"; }
  npm() { load_nvm; npm "$@"; }
  npx() { load_nvm; npx "$@"; }
  yarn() { load_nvm; yarn "$@"; }
  pnpm() { load_nvm; pnpm "$@"; }
fi
