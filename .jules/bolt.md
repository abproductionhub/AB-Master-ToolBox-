# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-04-24 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy-loading (using shims) defers the 250ms overhead from shell startup to the *first* time a Node command is run. This creates a noticeable lag for the user during their first interaction (e.g., running `npm start`).
**Action:** Implement a "fast-path" that manually resolves the default Node version's `bin` path at shell startup using lightweight built-ins (read, globbing). This allows shims to execute the binary directly via `command`, reducing first-call latency from ~250ms to <15ms while keeping shell startup overhead minimal (~3ms).
