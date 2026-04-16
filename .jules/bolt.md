# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Fast-path Optimization]
**Learning:** While lazy loading NVM via shims fixes shell startup time, it introduces a significant delay (200ms+) on the first execution of any shimmed command (node, npm, etc.) because it must then source the full NVM environment.
**Action:** Implement a "fast-path" that manually resolves the default Node version's bin directory from NVM aliases and prepends it to PATH during shell startup. This avoids shimming common commands while keeping shell startup fast (~15ms) and eliminating first-call latency.
