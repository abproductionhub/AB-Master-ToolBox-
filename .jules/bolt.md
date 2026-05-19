# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2024-05-23 - [NVM First-Call Latency]
**Learning:** Even with lazy loading, the first call to a Node command (like 'node' or 'npm') can be slow (~250ms) because it triggers a full sourcing of NVM's 'nvm.sh'.
**Action:** Implement a manual "fast-path" for NVM resolution that avoids sourcing 'nvm.sh' for common commands by directly resolving the default version's 'bin' path from NVM's alias and versions directories.
