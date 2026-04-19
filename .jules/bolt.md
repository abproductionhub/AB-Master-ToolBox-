# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Shim Latency]
**Learning:** While lazy loading NVM speeds up shell *startup*, it introduces a "first-call" penalty of ~250ms for commands like `node` or `npm` because the shims must source `nvm.sh` before executing.
**Action:** Implement a "fast-path" that manually resolves the default Node version's bin path and injects it into `PATH` immediately. This eliminates shim overhead for common commands while still deferring full NVM loading.
