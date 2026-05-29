# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-29 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy loading only fixes shell startup latency. The "first call" to a Node command still incurs the ~250ms penalty as it sources `nvm.sh`. This can be optimized by manually resolving the default Node version path in the shell and prepending it to `PATH`.
**Action:** Implement a `fast_load_nvm` path that bypasses `nvm.sh` for non-management commands (node, npm, etc.) by manually resolving aliases and version directories, reducing first-call latency by ~10x.
