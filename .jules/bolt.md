# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** While lazy-loading NVM (Node Version Manager) optimizes shell startup time, the first execution of a Node command (like `node` or `npm`) still incurs the full overhead (~250ms+) of sourcing `nvm.sh`. This "first-call latency" can be reduced by ~95% by manually resolving the default Node version's `bin` path using pure shell logic and prepending it to the `PATH`.
**Action:** Use a fast-path resolution strategy in lazy-loading shims to resolve aliases and version paths directly. Ensure robustness by unsetting shims to avoid recursion and providing a full NVM fallback.
