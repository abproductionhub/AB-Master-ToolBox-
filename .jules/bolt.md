# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** Lazy loading NVM effectively reduces shell startup time, but the first call to a shimmed command (like `node`) still suffers from a ~300ms latency penalty because it must source the full `nvm.sh`. This can be mitigated by implementing a "fast-path" in the shim that manually resolves the default version and updates the `PATH` using pure shell logic, bypassing the heavy initialization script for common execution paths.
**Action:** When shimming heavy tools for lazy loading, implement a shell-only fast-path for the most common use case (e.g., default version resolution) to minimize first-call execution latency.
