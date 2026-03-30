# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2024-05-23 - [NVM Fast-Path Portability]
**Learning:** Manual NVM fast-path resolution must be portable (avoiding GNU-only `sort -V`) and safe (maintaining shims as fallbacks) to avoid breaking environments like macOS/BSD while still providing performance wins.
**Action:** Always provide fallbacks for version sorting (`sort -V || sort`) and ensure shims are present if the fast-path fails to resolve.
