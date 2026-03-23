# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-22 - [NVM Lazy Loading with PATH Pre-population]
**Learning:** Pure lazy loading of NVM via shims makes Node binaries invisible to sub-processes or `which node` until a Node command is first run in the shell.
**Action:** Pre-populate the `PATH` with the NVM default version's `bin` directory while still using shims for full environment setup. This provides instant binary availability without the ~250ms startup cost of `nvm.sh`.
