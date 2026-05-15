# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [Optimized NVM First-Call Latency]
**Learning:** Sourcing `nvm.sh` on the first call to a shimmed command adds significant latency (~250ms). This can be bypassed by manually resolving the Node path from NVM aliases and directory structure in pure shell, reducing first-call latency to ~20ms.
**Action:** Implement a fast-path resolution for NVM lazy-loading with a full-load fallback. Always check that resolved path variables are non-empty before testing for directory existence (e.g., `[ -n "$_dir" ] && [ -d "$_dir/bin" ]`) to prevent accidental matches with root system directories.
