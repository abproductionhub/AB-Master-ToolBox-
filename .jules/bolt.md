# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy-loading (using shims that source `nvm.sh` on first use) defers startup overhead but causes a ~250ms delay ("cold start") when the user first runs a Node command.
**Action:** Implement a "fast-path" that manually resolves the default Node version and prepends its `bin` directory to the `PATH` during shell initialization. This provides instant access (~10ms) while still deferring the heavy NVM environment loading.
