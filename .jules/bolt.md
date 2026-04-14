# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-04-14 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy loading (shimming everything) solves shell startup overhead but shifts the delay (~240ms) to the first time a Node command is run. This "first-call tax" can be avoided for the default version.
**Action:** Implement a "fast-path" that manually resolves the default Node version's bin directory from `$NVM_DIR/alias/default` and prepends it to `PATH` during shell startup. This reduces first-call latency by ~15x (from ~240ms to ~16ms) while keeping shell startup fast.
