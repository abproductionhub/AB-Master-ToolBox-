# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-29 - [Optimizing NVM First-Call Latency]
**Learning:** Simple NVM lazy loading reduces shell startup time but leaves a "first-call penalty" (approx. 250ms) when the first Node command is executed, as it triggers a full `nvm.sh` source.
**Action:** Implement a "fast-path" that manually resolves the default Node version's `bin` directory from `$NVM_DIR/alias/default` and prepends it to `PATH`. This reduces first-call latency by ~10x (from ~260ms to ~25ms) while still allowing full NVM initialization as a fallback or for management commands.
