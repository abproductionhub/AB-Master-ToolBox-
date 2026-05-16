# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading NVM speeds up shell startup, the first execution of a shimmed command (like `node`) still suffers from a ~250ms delay because it must source the full `nvm.sh`.
**Action:** Implement a fast-path in the shim that manually resolves the default Node version's `bin` path using pure shell logic. This reduces first-call latency by over 90% (from ~250ms to ~20ms).
