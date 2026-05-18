# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2025-05-15 - [NVM First-Call Latency Optimization]
**Learning:** While NVM lazy loading fixes shell startup time, the first call to any Node command still suffers from the overhead of sourcing `nvm.sh` (~400ms). A "fast-path" that manually resolves the version and updates `PATH` can reduce this to ~20ms.
**Action:** Use a manual path resolution strategy for NVM tools, falling back to full sourcing for management commands like `nvm use`.
