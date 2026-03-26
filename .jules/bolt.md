# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-26 - [NVM Lazy-Loading First-Call Latency]
**Learning:** Traditional NVM lazy-loading using shims for `node`, `npm`, etc., solves shell startup latency but shifts the ~250ms cost to the first Node command call.
**Action:** Implement a "PATH fast-path" by pre-resolving the default Node version's `bin` directory and prepending it to the system `PATH`. This reduces the first-call latency from ~250ms to ~20ms while keeping shell startup fast.
