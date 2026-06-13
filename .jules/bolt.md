# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM First-Call Latency]
**Learning:** While lazy loading shims keep shell startup fast, the first execution of a Node command remains slow (~440ms) as it sources the full `nvm.sh`. This can be optimized to ~25ms by manually resolving the `default` alias and updating `PATH` using pure shell logic.
**Action:** Implement a fast-path in lazy-loading shims that resolves the Node binary path manually, bypassing the full NVM initialization for standard execution commands.
