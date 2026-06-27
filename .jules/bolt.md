# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Resolution]
**Learning:** Even with lazy loading, the first execution of a Node command is slow (~250ms) because it must source the entire `nvm.sh`. This can be bypassed for standard commands by manually resolving the default Node version path from `$NVM_DIR/alias/default`.
**Action:** Implement a "fast-path" in the lazy loader that resolves the binary path using pure shell logic (alias resolution + version globbing) and prepends it to `PATH`. This reduces first-call latency by ~90% (to ~20ms).
