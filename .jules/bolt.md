# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Lazy Loading "First Call" Latency]
**Learning:** Standard NVM lazy loading reduces shell startup but shifts the ~200-400ms penalty to the first Node command execution. This can be avoided by manually resolving the default Node version's `bin` path through pure shell logic (reading aliases and checking the filesystem).
**Action:** Implement a "fast-path" in NVM lazy-loading shims that directly resolves and adds the default Node path to `PATH`, falling back to the full `nvm.sh` only for management commands or when resolution fails.
