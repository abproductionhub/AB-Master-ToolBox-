# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-05 - [NVM Lazy Load Fast Path]
**Learning:** Even with lazy loading, the first call to a Node command can be slow (~250ms) because it triggers the full NVM initialization. A "fast path" that manually resolves the version from NVM's alias and versions directories can reduce this to ~20ms.
**Action:** Implement manual version resolution for lazy-loaded NVM shims to minimize first-call latency while keeping shell startup fast.
