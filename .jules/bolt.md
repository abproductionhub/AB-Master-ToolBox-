# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2024-05-21 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the first call to `node` or `npm` still incurs the full NVM startup penalty (approx. 350ms) because it sources `nvm.sh` before executing the command.
**Action:** Implement a "fast-path" resolution in the lazy-load script that manually finds the default Node version's `bin` path and prepends it to `PATH`. This reduces the first-call latency to ~20ms while still allowing full NVM initialization on demand.
