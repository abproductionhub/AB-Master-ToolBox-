# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Penalty]
**Learning:** Standard NVM lazy loading only solves the shell startup delay, but the first call to `node` or `npm` still takes ~250ms because it sources the full `nvm.sh`. This can be optimized by manually resolving the default version's `bin` path using pure shell logic.
**Action:** Implement a "fast-path" that resolves the Node version from `$NVM_DIR/alias/default` and prepends the directory to `PATH`. Ensure shims are unset only after successful resolution, and use `hash <cmd>` to update the shell's command cache.
