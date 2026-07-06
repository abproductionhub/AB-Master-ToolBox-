# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy-loading NVM fixes shell startup speed, the *first* call to `node` or `npm` still suffers from the ~250ms sourcing penalty. This can be bypassed by manually resolving the default Node version's `bin` path using pure shell logic.
**Action:** Implement a fast-path in NVM lazy loaders that manually prepends the default version's `bin` to `PATH`, reserving full `nvm.sh` sourcing only for the `nvm` command or as a fallback.
