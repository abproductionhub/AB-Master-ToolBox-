# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy loading NVM solves shell startup latency, the first call to any Node command still triggers a full NVM load, which can take ~250ms. This is because `nvm.sh` is heavy and does extensive environment checks.
**Action:** Implement a fast-path in the lazy loader that manually resolves the default Node version directory and updates the `PATH`. This reduces first-call latency by ~90% (from ~250ms to ~25ms) for the common case of using the default version.
