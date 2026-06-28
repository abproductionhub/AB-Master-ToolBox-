# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Optimization]
**Learning:** Even with lazy loading, the first call to a Node command can still be slow (~250ms) because it sources the full `nvm.sh`. This can be optimized by manually resolving the default Node version path from `$NVM_DIR/alias/default` and prepending it to `PATH`.
**Action:** Implement a fast-path that resolves the version bin directory using pure shell logic, only falling back to full NVM loading when necessary (e.g., for `nvm` management commands or if resolution fails).
