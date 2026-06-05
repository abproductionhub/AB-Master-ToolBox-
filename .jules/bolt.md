# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Lazy Loading First-Call Latency]
**Learning:** While lazy loading NVM speeds up shell startup, the first execution of a Node command still incurs the ~250ms penalty of sourcing `nvm.sh`. This can be optimized by manually resolving the default Node version and updating `PATH` using pure shell logic.
**Action:** Implement a "fast-path" in lazy loaders that attempts to resolve the default Node version and its `bin` directory from NVM's alias and version structure, falling back to full `nvm.sh` sourcing only if necessary.
