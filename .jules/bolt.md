# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy-Loading Shim Overhead]
**Learning:** While lazy-loading NVM speeds up shell startup, it introduces a "first-call" latency (approx. 150ms-200ms) because the first `node` or `npm` command must wait for `nvm.sh` to load. Additionally, even after NVM is loaded, shell functions (shims) can add a tiny but measurable overhead.
**Action:** Implement a "fast-path" that manually resolves the default Node version's `bin` path and prepends it to `PATH` during shell startup. This eliminates both the first-call latency and shim overhead for the default version while keeping shell startup extremely fast (~10ms).
