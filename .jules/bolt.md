# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM "First Call" Latency Optimization]
**Learning:** While lazy loading NVM speeds up shell startup, the first call to any shimmed command (like `node` or `npm`) still incurs the full NVM loading overhead (~250ms). This can be optimized by manually resolving the default Node version's `bin` path and prepending it to the `PATH`.
**Action:** Implement a `fast_load_nvm` function that attempts to resolve the default version via `$NVM_DIR/alias/default` and manual `PATH` updates, falling back to full NVM loading only when necessary.
