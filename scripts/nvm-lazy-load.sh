# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

_nvm_dir="${NVM_DIR:-$HOME/.nvm}"

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm
  unset NODE_VERSION_PATH

  # Load NVM if it exists
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  local _version _dir _i _version_clean
  _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)

  if [ -z "$_version" ]; then
    load_nvm
    "$@"
    return
  fi

  # Recursive alias resolution (up to 5 levels)
  _i=0
  while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version")
    _i=$((_i + 1))
  done

  # Strip leading 'v' if present
  _version_clean="${_version#v}"

  # Find the actual directory. If multiple exist, pick the highest version.
  if command -v sort >/dev/null 2>&1 && printf "v1\nv10" | sort -V >/dev/null 2>&1; then
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
  else
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    # Success! Found a valid Node bin directory.
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
    command "$@"
  else
    # Fallback to full NVM load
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
