# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading NVM speeds up shell startup, the *first* execution of a Node command still suffers from the ~250ms NVM initialization overhead. This can be bypassed for common commands by manually resolving the default Node version's `bin` path from NVM's alias and versions directories.
**Action:** Implement a fast-path in the lazy loader that resolves the `PATH` using pure shell logic, falling back to full NVM initialization only when necessary (e.g., for `nvm` management commands).
