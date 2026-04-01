# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Fast-Path Robustness]
**Learning:** While lazy-loading NVM via shims reduces shell startup time, the first call to `node` still incurs the overhead of sourcing `nvm.sh` (~600ms). A "fast-path" that manually resolves the default Node version and updates the `PATH` can reduce this to <20ms. However, this manual resolution must be portable (avoiding `ls -v`) and must include the original shims as a fallback to ensure Node remains accessible if resolution fails.
**Action:** Implement NVM fast-path with `sort -V` (and a fallback to `sort`) for version matching, and keep shims as a secondary mechanism to load the full environment.
