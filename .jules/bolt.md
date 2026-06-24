# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While standard NVM lazy loading fixes shell startup time, the *first* execution of a Node command still suffers from the 250ms NVM sourcing overhead. This can be bypassed for runtime commands by manually resolving the default version's `bin` path and updating `PATH` directly.
**Action:** Implement a "fast-path" in the lazy loader that resolves the default version via `$NVM_DIR/alias/default` and prepends it to `PATH` before executing the command. Fall back to full NVM loading only when necessary (e.g., for `nvm` management commands or if fast-path resolution fails).
