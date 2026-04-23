# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-22 - [NVM Lazy-Loading First-Call Latency]
**Learning:** While lazy-loading NVM optimizes shell startup, the first execution of `node`, `npm`, etc., still incurs the ~250ms sourcing overhead. This can be mitigated by resolving the default version's `bin` path during startup and prepending it to `PATH`.
**Action:** Implement a fast-path in lazy-load scripts that resolves the default version's `bin` path via pure shell logic (reading aliases and globbing versions), allowing instant execution of core commands while keeping shell startup fast.
