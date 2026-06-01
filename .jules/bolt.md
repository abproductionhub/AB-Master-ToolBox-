# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the first call to a shimmed Node command (like `node`, `npm`) still incurs a significant delay (~250-450ms) as it sources the full `nvm.sh` script.
**Action:** Implement a "fast path" resolution in the lazy-load script that manually resolves the default Node version's `bin` path using pure shell logic, bypassing `nvm.sh` for common executions.
