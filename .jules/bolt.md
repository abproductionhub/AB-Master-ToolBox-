# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency Optimization]
**Learning:** While lazy-loading NVM solves shell startup latency, the *first* call to `node` still incurs the full 250ms+ cost. This can be reduced by ~90% (to ~25ms) by manually resolving the default Node version's `bin` path from `$NVM_DIR/alias/default` and prepending it to `PATH`.
**Action:** Implement a "fast-path" for NVM lazy-loading that avoids sourcing `nvm.sh` for non-management commands. Use `command "$@"` and `unset -f` carefully to avoid infinite recursion in shell shims.
