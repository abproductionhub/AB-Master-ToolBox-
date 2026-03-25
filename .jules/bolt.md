# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-25 - [NVM Lazy-Loading: First-Call Latency]
**Learning:** Basic NVM lazy-loading using shims for `node`, `npm`, etc., solves shell startup latency (~6ms) but only defers the 250ms penalty to the first command execution ("cold start").
**Action:** Implement a "fast-path" for the default Node version by manually resolving `$NVM_DIR/alias/default` to its bin directory and prepending it to `PATH`. This provides instant shell startup AND instant first-call access (~30ms) for the primary version, only requiring a full load for the `nvm` command itself.
