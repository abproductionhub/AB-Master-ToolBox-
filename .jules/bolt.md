# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy Loading "First Call" Latency]
**Learning:** Standard NVM lazy-loading (sourcing `nvm.sh` on the first command call) merely defers the ~250ms penalty from shell startup to the first time `node` or `npm` is run. This creates a noticeable "lag" for the user.
**Action:** Implement a "fast-path" that pre-resolves the default Node version's `bin` path from `$NVM_DIR/alias/default` and prepends it to the `PATH`. Use the `command` keyword in shims to bypass function lookup and execute the binary instantly. This reduces first-call latency from ~240ms to ~20ms.
