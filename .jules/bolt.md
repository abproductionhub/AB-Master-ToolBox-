# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-06 - [NVM First-Call Latency Optimization]
**Learning:** Lazy loading NVM via shims can still leave a "first-call" lag of ~250ms+ because the first command triggers a full `nvm.sh` load. Shimming must also be careful to avoid infinite recursion if the fallback path or the fast path fails to correctly transition to the real binary.
**Action:** Use a "fast-path" that manually resolves the Node `bin` directory from NVM aliases and prepends it to `PATH`. Always use the `command` built-in within shims to safely call the real binary and prevent recursion. Ensure shims are `unset` as soon as the real binary is available.
