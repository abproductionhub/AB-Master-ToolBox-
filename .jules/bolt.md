# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy loading NVM speeds up shell startup, the first call to `node` or `npm` still suffers from a ~250ms penalty due to full NVM initialization. This can be optimized by manually resolving the default Node version and updating the `PATH` in a "fast-path" shell implementation.
**Action:** Implement a fast-path version resolution in the NVM shim that bypasses `nvm.sh` for common commands. Ensure robust recursion prevention by using the `command` keyword and unsetting shims before execution.
