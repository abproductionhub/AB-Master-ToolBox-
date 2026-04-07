# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Lazy Loading "First Call" Penalty]
**Learning:** Standard NVM lazy loading (using shims that source `nvm.sh` on first use) merely moves the ~1.2s delay from shell startup to the first `node`/`npm` command. This can be optimized by manually resolving the default Node version's `bin` path during shell startup (~10ms) and shimming commands to use that path directly if available.

**Action:** Implement a "fast-path" for the default version by resolving aliases in `$NVM_DIR/alias` and prepending the bin directory to `PATH`. Use the `command` keyword in shims to bypass the function and call the binary directly. Note: `command -v cmd` often returns the shim function itself, so use a tracking variable (like `NODE_VERSION_PATH`) to safely determine if the fast-path is active.
