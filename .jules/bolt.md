# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading NVM improves shell startup, the first call to 'node' or 'npm' still suffers a ~250ms penalty as it sources the full 'nvm.sh' script. This can be optimized by manually resolving the default Node version path in shell.
**Action:** Use a "fast-path" for Node commands that resolves 'bin' directory from NVM aliases and prepends it to PATH, avoiding full NVM initialization for non-management commands. Always include a fallback to 'load_nvm' for robustness.
