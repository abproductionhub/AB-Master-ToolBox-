# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency Optimization]
**Learning:** While NVM lazy loading (using shims) speeds up shell startup, it defers the overhead to the *first* execution of any Node command, often adding >250ms of latency to the first `node` or `npm` call.
**Action:** Manually resolve the default Node version's `bin` path by reading `$NVM_DIR/alias/default` and prepending it to the `PATH`. This allows the default Node version to be used instantly (saving ~250ms on the first call) while still lazy-loading the full NVM environment via an `nvm` shim for version management tasks.

## 2026-03-21 - [Shell Portability in Performance Scripts]
**Learning:** Using GNU-specific tools like `sort -V` in shell scripts can cause error output on non-GNU systems (like macOS/BSD). Performance optimizations should always fail silently or provide fallbacks to avoid degrading the developer experience with unexpected shell noise.
**Action:** Always suppress stderr when using platform-specific flags (e.g., `sort -V 2>/dev/null`) and provide a standard fallback (e.g., `|| sort`) to ensure scripts remain robust and portable.
