# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy loading NVM solves shell startup latency (~5ms), the first execution of a shimmed Node command still incurs the full NVM initialization cost (~250ms).
**Action:** Implement a "fast-path" resolution in the lazy loader that manually finds the default Node version's `bin` directory and prepends it to the `PATH`. This reduces first-call latency by ~10x (to ~25ms) while preserving full NVM functionality through a fallback mechanism.
