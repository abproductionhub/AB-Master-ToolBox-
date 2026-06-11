# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Resolution]
**Learning:** Even with NVM lazy loading (shims), the first execution of a Node command is slow (~450ms) because it sources the full `nvm.sh`. This "first-call latency" can be eliminated by manually resolving the Node binary path using pure shell logic.
**Action:** Implement a fast-path in `nvm-lazy-load.sh` that resolves the default version's `bin` path from NVM aliases and prepends it to `PATH` before unsetting shims.
