# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency Optimization]
**Learning:** While lazy loading improves shell startup, the *first* call to a shimmed command still incurs the 250ms NVM load penalty. Most shells only need the `bin` directory in `PATH` for standard Node operations.
**Action:** Implement a "fast-path" that manually resolves the default Node version by reading NVM alias files. Prepend the resolved `bin` to `PATH` directly to bypass the full NVM initialization for non-management commands.
