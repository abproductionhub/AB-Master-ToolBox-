# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Traditional NVM lazy loading (deferring `source nvm.sh`) only solves the shell startup problem. The first execution of a Node command still incurs a heavy penalty (200ms-500ms) because it performs a full NVM load at that moment.
**Action:** Implement a "fast path" for the first call that manually resolves the default Node version's `bin` directory from NVM's internal alias and version structure, prepending it to `PATH` in ~15ms.
