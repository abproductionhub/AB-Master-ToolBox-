# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Resolution]
**Learning:** Lazy loading NVM via shims solves shell startup overhead, but the "first-call" penalty remains high (~300ms) because `nvm.sh` is slow.
**Action:** Implement a manual "fast-path" resolution in the lazy loader to resolve the default Node version and update `PATH` directly, reducing first-call latency by >90%.
