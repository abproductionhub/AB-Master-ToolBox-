# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** While NVM lazy loading fixes shell startup time, the first execution of a Node command still incurs a ~200ms-400ms penalty because it sources the full `nvm.sh`. This can be bypassed for common commands by manually resolving the default version's `bin` path and prepending it to `PATH`.
**Action:** Implement a "fast path" in NVM shims to resolve the default version via `alias/default` and update `PATH` directly, falling back to full `nvm.sh` only for management commands or if resolution fails.
