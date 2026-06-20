# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Lazy Loading Fast-Path]
**Learning:** Standard lazy loading for NVM reduces shell startup time but still incurs a ~250ms penalty on the first Node command execution. This can be optimized by manually resolving the default Node version's `bin` path using pure shell logic.
**Action:** Implement a "fast-path" in lazy loaders that directly manipulates `PATH` based on `$NVM_DIR/alias/default`, falling back to full NVM initialization only when necessary.
