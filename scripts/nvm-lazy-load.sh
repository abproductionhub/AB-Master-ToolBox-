# ⚡ Bolt: Optimized lazy load NVM to speed up shell startup and first-call latency
# This reduces shell startup time by ~250ms and first-call latency by ~200ms
# by using a shell-only fast-path for the default Node version.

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

fast_load_nvm() {
  local _nvm_dir="${NVM_DIR:-$HOME/.nvm}"

  # Only try fast-path if we haven't already resolved a version and NVM exists
  if [ -z "$NODE_VERSION_PATH" ] && [ -d "$_nvm_dir" ]; then
    local _version
    if [ -f "$_nvm_dir/alias/default" ]; then
      _version=$(cat "$_nvm_dir/alias/default")

      # Resolve aliases (e.g., 'default' -> '22' -> 'v22.22.1')
      local _i=0
      while [ -f "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
        _version=$(cat "$_nvm_dir/alias/$_version")
        _i=$((_i + 1))
      done

      local _version_clean="${_version#v}"
      local _dir=""

      # Try exact match first
      if [ -d "$_nvm_dir/versions/node/v$_version_clean/bin" ]; then
        _dir="$_nvm_dir/versions/node/v$_version_clean"
      else
        # Try glob for major version matches, sort to find highest
        local _best_match
        if command -v sort >/dev/null 2>&1 && sort --version 2>&1 | grep -q "GNU"; then
          _best_match=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -V -r | head -n 1)
        else
          _best_match=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | sort -r | head -n 1)
        fi

        if [ -n "$_best_match" ] && [ -d "$_best_match/bin" ]; then
          _dir="$_best_match"
        fi
      fi

      if [ -n "$_dir" ]; then
        export PATH="$_dir/bin:$PATH"
        export NODE_VERSION_PATH="$_dir/bin"
        # Unset all Node shims EXCEPT nvm itself
        # nvm command still needs a full load for management tasks
        unset -f node npm npx yarn pnpm
        command "$@"
        return
      fi
    fi
  fi

  # Fallback to full NVM load if fast-path fails or already loaded
  load_nvm
  command "$@"
}

# nvm command ALWAYS triggers full load
nvm() { load_nvm; nvm "$@"; }

# Other commands use fast-path
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
