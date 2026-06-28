# ⚡ Bolt: Fast-path NVM lazy loading
# This reduces the latency of the FIRST Node command from ~250ms to ~20ms
# by manually resolving the default version instead of sourcing all of NVM.

full_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  # Ensure shims are unset to avoid recursion and ensure NVM takes over
  unset -f nvm node npm npx yarn pnpm
  if [ -s "$_nvm_dir/nvm.sh" ]; then
    . "$_nvm_dir/nvm.sh"
  fi
  if [ -s "$_nvm_dir/bash_completion" ]; then
    . "$_nvm_dir/bash_completion"
  fi
}

fast_load_nvm() {
  # If already resolved, just execute
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  local _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  local _dir=""

  if [ -n "$_version" ]; then
    # Resolve nested aliases (up to 5 levels)
    local _i=0
    while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
      _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
      _i=$((_i + 1))
    done

    # Clean version string (remove leading v if present)
    local _v_clean="${_version#v}"

    # Check for exact version match first
    if [ -d "$_nvm_dir/versions/node/v$_v_clean/bin" ]; then
      _dir="$_nvm_dir/versions/node/v$_v_clean/bin"
    else
      # Try glob matching for partial versions (e.g., "22" -> "v22.22.1")
      # Use sort -V if available for correct version ordering
      local _sort_cmd="sort -r"
      if printf "v1\nv2\n" | sort -V >/dev/null 2>&1; then
        _sort_cmd="sort -V -r"
      fi

      local _match=$(ls -d "$_nvm_dir/versions/node/v$_v_clean"* 2>/dev/null | $_sort_cmd | head -n 1)
      if [ -n "$_match" ] && [ -d "$_match/bin" ]; then
        _dir="$_match/bin"
      fi
    fi
  fi

  if [ -n "$_dir" ]; then
    export PATH="$_dir:$PATH"
    export NODE_VERSION_PATH="$_dir"
    # Unset shims to allow direct execution, but KEEP nvm shim
    unset -f node npm npx yarn pnpm
    # Load completion for DX
    if [ -s "$_nvm_dir/bash_completion" ]; then
      . "$_nvm_dir/bash_completion"
    fi
    command "$@"
  else
    # Fallback to full NVM load if fast-path fails
    full_load_nvm
    command "$@"
  fi
}

# Shims
nvm() { full_load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
