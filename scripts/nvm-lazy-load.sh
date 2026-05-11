# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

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

# ⚡ Bolt: Fast-path for Node resolution
# Manually prepends the default Node version to PATH to avoid the overhead
# of sourcing nvm.sh (~250ms) for common commands.
fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$_nvm_dir/alias/default" ]; then
    local _version=$(cat "$_nvm_dir/alias/default")
    local _version_clean="${_version#v}"

    # Resolve the highest version matching the alias (e.g. 22 -> v22.22.1)
    # Using 'ls' and 'sort -V' for robust version ordering
    local _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export PATH="$_dir/bin:$PATH"
      # Remove shims except nvm (which still needs full load for management)
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast-path fails
  load_nvm
  "$@"
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
