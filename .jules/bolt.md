# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Fast-Path Optimization]
**Learning:** Even with lazy loading, the *first* call to `node` or `npm` triggers a ~230ms delay as `nvm.sh` is sourced. This "cold start" latency can be eliminated by manually resolving the default Node version's `bin` path from `$NVM_DIR/alias/default` and prepending it to `PATH` during shell initialization.
**Action:** Implement a fast-path that injects the default Node `bin` directory directly into `PATH`, deferring full NVM loading only for management commands like `nvm`. Always ensure environment cleanliness by removing Python artifacts (`__pycache__`) after benchmarking.
