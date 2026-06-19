# ⚡ Bolt: Lazy load NVM with fast-path optimization
# This reduces shell startup time and initial Node command latency.
# The fast-path resolves the default Node version without sourcing all of NVM.

_nvm_dir="${NVM_DIR:-$HOME/.nvm}"

load_nvm() {
  unset -f nvm node npm npx yarn pnpm
  [ -s "$_nvm_dir/nvm.sh" ] && . "$_nvm_dir/nvm.sh"
  [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
}

fast_load_nvm() {
  if [ -n "$NODE_VERSION_PATH" ]; then
    command "$@"
    return
  fi

  local _version _dir _i _v_flag="V"
  printf "v1\nv2\n" | sort -V >/dev/null 2>&1 || _v_flag=""

  _version=$(cat "$_nvm_dir/alias/default" 2>/dev/null)
  for _i in 1 2 3 4 5; do
    [ -s "$_nvm_dir/alias/$_version" ] || break
    _version=$(cat "$_nvm_dir/alias/$_version" 2>/dev/null)
  done

  _version="${_version#v}"
  _dir=$(ls -d "$_nvm_dir/versions/node/v$_version"* 2>/dev/null | sort -${_v_flag}r | head -n1)

  if [ -n "$_dir" ] && [ -d "$_dir/bin" ]; then
    export NODE_VERSION_PATH="$_dir/bin"
    export PATH="$NODE_VERSION_PATH:$PATH"
    unset -f node npm npx yarn pnpm
    [ -s "$_nvm_dir/bash_completion" ] && . "$_nvm_dir/bash_completion"
    command "$@"
  else
    load_nvm
    command "$@"
  fi
}

nvm() { load_nvm; nvm "$@"; }
node() { fast_load_nvm node "$@"; }
npm() { fast_load_nvm npm "$@"; }
npx() { fast_load_nvm npx "$@"; }
yarn() { fast_load_nvm yarn "$@"; }
pnpm() { fast_load_nvm pnpm "$@"; }
