# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-02 - [NVM First-Call Latency]
**Learning:** Lazy loading NVM via shims that source `nvm.sh` on first use shifts the ~250ms overhead from shell startup to the first tool execution. This can be mitigated by a "fast-path" that manually resolves the default Node version's `bin` directory and prepends it to `PATH` using pure shell logic, reducing overhead to < 20ms.
**Action:** Implement manual version resolution as a fast-path for lazy-loaded tools, while maintaining a fallback to the full environment loader for management commands like `nvm`.
