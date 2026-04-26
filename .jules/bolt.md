# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** While lazy loading improves shell startup, the "first call" to a Node command still pays the full 250ms NVM loading penalty. In high-frequency command execution (e.g., CI/CD or scripts), this becomes a bottleneck.
**Action:** Implement a "fast-path" that manually resolves the default Node version bin path from `$NVM_DIR/alias/default` and prepends it to `PATH` during shell startup. Use `command <cmd>` in shims to bypass full NVM load for core commands.
