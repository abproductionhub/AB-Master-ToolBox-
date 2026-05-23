# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy-loading (sourcing `nvm.sh` on first command) reduces shell startup but moves the ~250ms overhead to the first Node command execution. This can be optimized by manually resolving the default Node version's `bin` path using pure shell logic, bypassing `nvm.sh` for common execution paths.
**Action:** Implement a "fast-path" in lazy-loading shims that resolves `alias/default`, follows alias chains, and prepends the correct `bin` directory to `PATH` directly. Ensure fallback to full `nvm.sh` for management commands or if resolution fails.
