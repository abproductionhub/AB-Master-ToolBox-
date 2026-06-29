# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Optimization]
**Learning:** Even with lazy loading, the first call to a shimmed Node command can be slow (~250ms) if it sources the full `nvm.sh`. This can be optimized by manually resolving the default Node version and updating the `PATH` directly.
**Action:** Implement a fast-path in NVM lazy loaders that manually resolves the default alias and version directory, bypassing the full NVM initialization for core commands like `node` and `npm`.
