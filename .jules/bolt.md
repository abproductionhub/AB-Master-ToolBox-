# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** Even with lazy loading shims, the *first* execution of a Node command is slow (~250ms) because it must source the full `nvm.sh`. This can be optimized by implementing a "fast-path" that manually resolves the default Node version directory from NVM's alias and version files.
**Action:** Implement manual resolution in the lazy loader to prepend the Node `bin` path to `PATH` directly, bypassing `nvm.sh` for standard command execution while falling back to full load for NVM management commands.
