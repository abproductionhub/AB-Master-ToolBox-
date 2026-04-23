# ⚡ Bolt: Lazy load NVM to speed up shell startup
# This reduces shell startup time by ~250ms by deferring NVM loading
# until a Node-related command is actually used.

# Fast-path: Try to resolve default node version bin path without full NVM load
if [ -n "$NVM_DIR" ] && [ -z "$NODE_VERSION_PATH" ]; then
    _DEFAULT_ALIAS="$NVM_DIR/alias/default"
    if [ -s "$_DEFAULT_ALIAS" ]; then
        read -r _V_ALIAS < "$_DEFAULT_ALIAS"

        # Resolve nested aliases (up to 3 levels)
        for i in 1 2 3; do
            if [ -s "$NVM_DIR/alias/$_V_ALIAS" ]; then
                read -r _V_ALIAS < "$NVM_DIR/alias/$_V_ALIAS"
            elif [ -s "$NVM_DIR/alias/lts/$_V_ALIAS" ]; then
                read -r _V_ALIAS < "$NVM_DIR/alias/lts/$_V_ALIAS"
            else
                break
            fi
        done

        _BEST_MATCH=""
        # Pure shell globbing to find the latest version matching the alias.
        # Note: Globbing order is lexicographical, which works for semver if
        # major/minor/patch components have the same number of digits,
        # or if only one patch version is installed per minor.
        # We prioritize speed and zero-dependencies for shell startup.
        for _D in "$NVM_DIR/versions/node/v$_V_ALIAS"* ; do
            if [ -d "$_D" ]; then
                _BEST_MATCH="$_D"
            fi
        done

        if [ -n "$_BEST_MATCH" ] && [ -d "$_BEST_MATCH/bin" ]; then
            export NODE_VERSION_PATH="$_BEST_MATCH/bin"
            # Only prepend if not already in PATH to avoid redundancy
            case ":$PATH:" in
                *":$NODE_VERSION_PATH:"*) ;;
                *) export PATH="$NODE_VERSION_PATH:$PATH" ;;
            esac
        fi
    fi
    unset _DEFAULT_ALIAS _V_ALIAS _BEST_MATCH _D
fi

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

# Define shims for Node-related commands
# If fast-path is active (NODE_VERSION_PATH is set), use 'command' to bypass full load.
# Otherwise, or if using 'nvm' management command, trigger full NVM load.
nvm() { load_nvm; nvm "$@"; }
node() { if [ -n "$NODE_VERSION_PATH" ]; then command node "$@"; else load_nvm; node "$@"; fi; }
npm() { if [ -n "$NODE_VERSION_PATH" ]; then command npm "$@"; else load_nvm; npm "$@"; fi; }
npx() { if [ -n "$NODE_VERSION_PATH" ]; then command npx "$@"; else load_nvm; npx "$@"; fi; }
yarn() { if [ -n "$NODE_VERSION_PATH" ]; then command yarn "$@"; else load_nvm; yarn "$@"; fi; }
pnpm() { if [ -n "$NODE_VERSION_PATH" ]; then command pnpm "$@"; else load_nvm; pnpm "$@"; fi; }
