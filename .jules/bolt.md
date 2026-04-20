# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** While basic lazy-loading (using shims) keeps shell startup fast, the first execution of any shimmed command (like `node`) still suffers the ~250ms NVM initialization penalty.
**Action:** Implement a "fast-path" that manually resolves the default Node version and prepends it to `PATH` during shell startup. This eliminates the shim overhead and the first-call delay, reducing it from ~250ms to ~20ms.
