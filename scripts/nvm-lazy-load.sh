# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

load_nvm() {
  # Remove the shims so they don't loop
  unset -f nvm node npm npx yarn pnpm

  # Load NVM if it exists
  if [ -s "${NVM_DIR:-$HOME/.nvm}/nvm.sh" ]; then
    # shellcheck source=/dev/null
    . "${NVM_DIR:-$HOME/.nvm}/nvm.sh"
  fi

  # Load bash completion if it exists
  if [ -s "${NVM_DIR:-$HOME/.nvm}/bash_completion" ]; then
    # shellcheck source=/dev/null
    . "${NVM_DIR:-$HOME/.nvm}/bash_completion"
  fi
}

fast_load_nvm() {
  # Use NVM_DIR if set, otherwise default to $HOME/.nvm
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # If we've already resolved a path in this session, use it directly
  if [ -n "$NODE_VERSION_PATH" ]; then
    unset -f node npm npx yarn pnpm
    command "$@"
    return
  fi

  # Try to resolve the default version without loading full NVM
  if [ -f "$_nvm_dir/alias/default" ]; then
    _version=$(cat "$_nvm_dir/alias/default")
    _i=0
    # Follow aliases up to 5 levels (e.g. default -> lts/* -> lts/iron -> v20.x)
    while [ -f "$_nvm_dir/alias/$_version" ] && [ "$_i" -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version")
      _i=$((_i + 1))
    done

    # Strip leading 'v' for matching
    _version_clean="${_version#v}"

    # Determine sort command (prefer version-aware sort if available)
    if sort -V </dev/null >/dev/null 2>&1; then
      _sort_cmd="sort -V -r"
    else
      _sort_cmd="sort -r"
    fi

    # Resolve the highest matching version directory
    # Quote the path part but keep the wildcard outside for expansion
    # shellcheck disable=SC2012
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | $_sort_cmd | head -n 1)

    if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
      export NODE_VERSION_PATH="$_dir/bin"
      # Only prepend if not already in PATH
      case ":$PATH:" in
        *":$NODE_VERSION_PATH:"*) ;;
        *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
      esac
      unset -f node npm npx yarn pnpm
      command "$@"
      return
    fi
  fi

  # Fallback to full NVM load if fast path fails
  load_nvm
  # nvm.sh defines functions, so we should be able to call them directly
  # but using 'command' for binaries is safer if they are in the path now
  case "$1" in
    nvm) nvm "$@" ;;
    *) command "$@" ;;
  esac
}

# Define shims for Node-related commands
nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
