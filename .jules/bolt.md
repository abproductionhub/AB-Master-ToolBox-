# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-20 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy-loading solves shell startup overhead but introduces a "first-call penalty" of ~250ms when the first Node command is run.
**Action:** Implement a "fast-path" by manually resolving the default Node version's bin directory from `$NVM_DIR/alias/default` and prepending it to `PATH`. Use `command <cmd>` in shims to bypass full NVM loading for the default version, reducing first-call latency to < 15ms.
