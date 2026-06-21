# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Resolution]
**Learning:** Even with lazy loading, sourcing `nvm.sh` on the first command execution can still add ~250ms of latency. A "fast-path" that manually resolves the default Node version and updates the `PATH` can reduce this first-call latency to ~25ms (a 10x improvement).
**Action:** Implement manual version resolution for the default alias to bypass full NVM loading for standard Node commands, while keeping the `nvm` shim for management tasks. Always ensure `__pycache__` is removed before submitting when using Python benchmarks.
