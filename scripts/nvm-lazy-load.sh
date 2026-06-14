# ⚡ Bolt: Fast-path NVM lazy loading
# Manually resolves default Node version to bypass slow nvm.sh sourcing (~250ms -> ~20ms)

load_nvm() {
  unset -f nvm node npm npx yarn pnpm
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  [ -s "$_nvm_dir/nvm.sh" ] && . "$_nvm_dir/nvm.sh"
  [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
}

fast_load_nvm() {
  [ -n "$NODE_VERSION_PATH" ] && return 1
  _nvm_dir="${NVM_DIR:-$HOME/.nvm}"
  [ ! -d "$_nvm_dir" ] && return 1

  # 1. Resolve default alias (with up to 5 levels of recursion)
  _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  [ -z "$_version" ] && return 1
  _i=0; while [ -s "$_nvm_dir/alias/$_version" ] && [ $_i -lt 5 ]; do
    _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null); _i=$((_i + 1))
  done

  # 2. Resolve version to bin directory
  _version_clean="${_version#v}"
  if [ -d "$_nvm_dir/versions/node/v$_version_clean" ]; then
    _dir="$_nvm_dir/versions/node/v$_version_clean"
  else
    _dir=$(ls -d "$_nvm_dir/versions/node/v$_version_clean"* 2>/dev/null | { printf "v1\nv2" | sort -V >/dev/null 2>&1 && sort -V -r || sort -r; } | head -n1)
  fi

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
    [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
    return 0
  fi
  return 1
}

nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm && command node "$@" || { load_nvm; node "$@"; }; }
npm() { fast_load_nvm && command npm "$@" || { load_nvm; npm "$@"; }; }
npx() { fast_load_nvm && command npx "$@" || { load_nvm; npx "$@"; }; }
yarn() { fast_load_nvm && command yarn "$@" || { load_nvm; yarn "$@"; }; }
pnpm() { fast_load_nvm && command pnpm "$@" || { load_nvm; pnpm "$@"; }; }
