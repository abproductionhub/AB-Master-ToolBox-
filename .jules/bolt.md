# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the first execution of a Node command is delayed by the time it takes to source `nvm.sh` (approx. 200ms). This can be optimized by manually resolving the default Node version and updating the `PATH` in a "fast-path" implementation.
**Action:** Implement a fast-path for Node commands that bypasses `nvm.sh` sourcing when the default version is already installed and can be resolved via alias files.
