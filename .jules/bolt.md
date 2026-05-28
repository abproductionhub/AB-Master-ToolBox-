# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Lazy loading NVM via shims solves shell startup time but shifts the ~250ms penalty to the *first* command execution (node, npm, etc.). This can be optimized by manually resolving the Node bin path from NVM's alias/version structure using pure shell logic, avoiding the heavy `nvm.sh` sourcing entirely for common commands.
**Action:** Implement a "fast-path" resolution in NVM shims that prepends the resolved bin directory to PATH and unsets shims, falling back to full NVM sourcing only if manual resolution fails or management commands (nvm) are called.
