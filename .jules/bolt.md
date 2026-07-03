# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Resolution]
**Learning:** Even with lazy loading, the first execution of a shimmed command (like `node`) suffers from the full NVM initialization penalty (~200ms). This can be bypassed by manually resolving the default Node version directory from NVM's alias files and directly updating the `PATH` using pure shell logic.
**Action:** Implement a "fast-path" that attempts to resolve and prepend the default Node version's `bin` directory to `PATH` before falling back to full `nvm.sh` sourcing. Ensure shims are unset once the path is resolved to allow direct execution.
