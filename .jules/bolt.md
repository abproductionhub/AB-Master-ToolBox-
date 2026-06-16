# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Lazy Loading First-Call Latency]
**Learning:** While basic lazy loading makes shell startup fast, the *first* call to a Node command still incurs the full 250ms+ NVM initialization cost. This can be optimized by manually resolving the default Node version's `bin` path using pure shell logic, which is ~6-10x faster than sourcing `nvm.sh`.
**Action:** Implement a fast-path for NVM lazy loaders that resolves aliases and version directories directly for the default version, falling back to a full load only when necessary.
