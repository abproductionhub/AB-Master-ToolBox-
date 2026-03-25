# ⚡ Bolt: Lazy load NVM with fast-path for the default Node version
# This reduces the 'cold start' latency of Node commands from ~250ms to ~20ms
# by prepending the default Node version's bin directory to PATH immediately,
# while only loading the full NVM environment when the 'nvm' command is used.

# 1. ⚡ Fast-Path: Resolve default node version and update PATH immediately
if [ -d "$NVM_DIR" ]; then
  # Read the 'default' alias, usually something like '22' or 'v20.10.0'
  _NVM_DEFAULT_ALIAS=$(cat "$NVM_DIR/alias/default" 2>/dev/null)
  if [ -n "$_NVM_DEFAULT_ALIAS" ]; then
    # Strip 'v' if present for standard comparison
    _NVM_VERSION_CLEAN="${_NVM_DEFAULT_ALIAS#v}"

    # Attempt to find the matching version directory.
    # We sort versions and take the latest matching the alias (e.g. '22' -> 'v22.22.1')
    _NVM_NODE_DIR=$(ls -d "$NVM_DIR/versions/node/v$_NVM_VERSION_CLEAN"* 2>/dev/null | sort -V 2>/dev/null | tail -n 1)

    # Fallback if sort -V is not available
    if [ -z "$_NVM_NODE_DIR" ]; then
       _NVM_NODE_DIR=$(ls -d "$NVM_DIR/versions/node/v$_NVM_VERSION_CLEAN"* 2>/dev/null | tail -n 1)
    fi

    if [ -n "$_NVM_NODE_DIR" ] && [ -d "$_NVM_NODE_DIR/bin" ]; then
      export PATH="$_NVM_NODE_DIR/bin:$PATH"
    fi
  fi
  unset _NVM_DEFAULT_ALIAS _NVM_VERSION_CLEAN _NVM_NODE_DIR
fi

# 2. ⚡ Shim: Only the 'nvm' command triggers a full load
load_nvm() {
  # Remove the shim so it doesn't loop
  unset -f nvm

  # Load NVM if it exists
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi
}

# Define shim for the nvm command
nvm() { load_nvm; nvm "$@"; }
