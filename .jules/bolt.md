# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Fast-Path for Default Version]
**Learning:** Shimming `node` and `npm` for NVM lazy-loading reduces shell startup time but shifts the ~250-600ms overhead to the FIRST command execution. This latency can be avoided for the default version by manually resolving the binary path and prepending it to `PATH` during shell initialization.
**Action:** Implement a "fast-path" that resolves `$NVM_DIR/alias/default` (including nested aliases) and adds the corresponding bin directory to `PATH` immediately. Only use shims as a fallback if the fast-path resolution fails.
