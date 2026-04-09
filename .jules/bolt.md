# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy Loading First-Call Latency]
**Learning:** Standard NVM lazy loading (using shims that source `nvm.sh` on first use) merely defers the ~250ms overhead from shell startup to the first command execution. While startup is fast, the first `node` or `npm` call is sluggish.
**Action:** Implement a "fast-path" by manually resolving the default Node version bin path from `$NVM_DIR/alias/default` and prepending it to the `PATH`. Use `read -r` instead of `$(cat ...)` to avoid subshell overhead during shell initialization. This makes both shell startup and the first Node command nearly instant (~10ms).
