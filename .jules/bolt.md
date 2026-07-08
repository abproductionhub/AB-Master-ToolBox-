# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** Naive NVM lazy loading simply shifts the ~250ms startup delay to the first execution of a Node command. This can be mitigated by implementing a "fast-path" that manually resolves the binary path via `$NVM_DIR/alias/default` and prepends it to `PATH` instead of sourcing the full `nvm.sh`.
**Action:** Prioritize manual path resolution for Node binaries in lazy loaders, falling back to full initialization only when NVM-specific functions or the `nvm` command itself are required.
