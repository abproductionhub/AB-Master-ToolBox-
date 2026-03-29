# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy-Loading First-Call Latency]
**Learning:** Standard NVM lazy-loading (via shims) only solves shell startup overhead; it defers the ~250ms latency to the *first* Node-related command (e.g., `node -v`).
**Action:** Implement a "fast-path" that resolves the default Node version and prepends its `bin` directory to `PATH` during shell initialization. This keeps shell startup fast while making the first `node` call near-instant (~20ms).
