# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy loading shifts the ~250ms overhead from shell startup to the first time a Node command is run. This "first-call tax" can be annoying in short-lived scripts or CI environments.
**Action:** Implement a fast-path in lazy-loading shims that manually resolves the default Node version's `bin` path and updates `PATH` directly. This can reduce first-call latency from ~250ms to <20ms while still allowing a full fallback to `nvm.sh` if needed.
