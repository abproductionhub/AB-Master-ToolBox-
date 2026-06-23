# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Lazy Loader Fast-Path]
**Learning:** While basic NVM lazy loading (shimming commands to source `nvm.sh` on demand) saves time during shell startup, it still imposes a ~250ms penalty on the *first* Node command executed. This can be avoided by manually resolving the default Node version's binary path from `$NVM_DIR/alias/default`.
**Action:** Implement a fast-path resolution in the lazy loader that prepends the resolved version's `bin` directory to `PATH` and unsets shims. Use `sort -V` for robust version matching and include a fallback to the full `nvm.sh` load for management commands or if resolution fails.
