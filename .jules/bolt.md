# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the *first* call to a Node command (like `node -v`) still incurs the full NVM initialization cost (~250ms) as it sources `nvm.sh`. This "initial lag" is noticeable to users.
**Action:** Implement a fast-path resolution in the shell shim that manually resolves the `default` NVM alias and updates `PATH` using pure shell logic. This reduces first-call latency to ~15ms while maintaining a fallback to the full NVM initialization for management commands or complex scenarios.
