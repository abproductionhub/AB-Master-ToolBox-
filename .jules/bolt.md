# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the first call to a Node command can be slow (~250ms) because it triggers the full sourcing of `nvm.sh`. This can be optimized by implementing a "fast-path" that manually resolves the Node version and updates `PATH`.
**Action:** Use manual version resolution and `PATH` manipulation for Node-related shims to achieve sub-50ms first-call latency, while keeping `nvm` as a trigger for full management features.
