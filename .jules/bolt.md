# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** Standard NVM lazy-loading still incurs a significant penalty (~250ms) on the *first* execution of a Node command because it must source the entire `nvm.sh` logic.
**Action:** Implement a "fast-path" that manually resolves the Node bin path from NVM's internal alias/version structure. This reduces first-call latency by ~90% (from ~260ms to ~28ms) while maintaining shell startup at ~5ms. Ensure robust fallbacks to the official loader if manual resolution fails.
