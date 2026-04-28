# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy Loading First-Call Latency]
**Learning:** Standard NVM lazy loading simply defers the 250ms+ overhead to the first Node command call. This can be optimized by manually resolving the default Node version's `bin` path using pure shell logic.
**Action:** Implement a fast-path resolution in lazy-load shims that reads `$NVM_DIR/alias/default` and prepends the path to `PATH` directly, reducing first-call latency to ~10ms.
