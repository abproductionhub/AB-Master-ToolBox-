# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy loading NVM improves shell startup, the first execution of a shimmed command still incurs the full `nvm.sh` overhead (approx. 250ms).
**Action:** Implement a "fast-path" that manually resolves the default Node version directory and prepends it to `PATH`, reducing first-call latency to ~25ms.
