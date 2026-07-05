# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Optimization]
**Learning:** While lazy loading NVM improves shell startup, the first call to any shimmed Node command still incurs a ~250ms penalty as it sources the full NVM environment. This can be optimized by manually resolving the default Node version's bin directory and prepending it to PATH.
**Action:** Implement a fast-path in the NVM lazy loader that reads alias files directly, handles alias recursion (e.g., lts/iron), and uses version-aware sorting (`sort -V`) to select the correct binary path without sourcing `nvm.sh`.
