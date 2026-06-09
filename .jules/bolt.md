# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading NVM solves shell startup overhead, it merely shifts the ~250ms delay to the first time a Node command is run. This delay can be significantly reduced by manually resolving the default version's `bin` path using shell logic, bypassing the full `nvm.sh` initialization.
**Action:** Implement a "fast-path" for NVM lazy loading that resolves version aliases and directory paths directly in the shell, with a reliable fallback to the full NVM loader for management commands or complex cases.
