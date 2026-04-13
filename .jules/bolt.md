# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-04-13 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy loading (using shims) defers the ~250ms overhead from shell startup to the *first* execution of a Node command. This "first-call" latency can be jarring for developers.
**Action:** Implement a "fast-path" that manually resolves the default Node version and prepends its `bin` directory to `PATH`. This keeps shell startup fast while making the first Node command execution near-instant (~14ms).
