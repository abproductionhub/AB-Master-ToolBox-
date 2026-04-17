# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy Loading "First-Call" Latency]
**Learning:** Standard NVM lazy-loading shims solve shell startup lag but introduce a ~250ms delay to the *first* Node command executed (the time taken to source `nvm.sh`).
**Action:** Implement a "fast-path" that manually resolves the default Node version's `bin` directory from `$NVM_DIR/alias/default` and injects it directly into `PATH`. This avoids shimming core commands and eliminates the first-call penalty while keeping startup fast.
