# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy-Loading Fast-Path]
**Learning:** While lazy-loading NVM prevents overhead during shell *startup*, the *first* call to a Node-related command still suffers from the ~250ms delay as `nvm.sh` is sourced.
**Action:** Implement a "fast-path" that manually resolves the default Node version's `bin` directory from `$NVM_DIR/alias/default` and prepends it to the `PATH`. This allows shims to use the `command` keyword to execute binaries directly, reducing first-call latency by ~90% (from ~220ms to ~20ms).
