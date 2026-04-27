# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-20 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading NVM improves shell startup, it defers the ~250ms initialization cost to the first time a Node-related command is run. This can be mitigated by a "fast-path" that manually resolves the default Node version's `bin` path and prepends it to `PATH`.
**Action:** Use pure shell logic (reading aliases and globbing) to resolve the default Node version without sourcing the full `nvm.sh`. This reduces first-call latency from ~200ms to ~10ms. Always unset shims after a successful fast-path load to ensure subsequent calls have zero overhead.
