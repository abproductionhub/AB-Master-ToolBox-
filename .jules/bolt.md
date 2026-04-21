# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-04-21 - [NVM Fast-path vs Subshells]
**Learning:** Using subshells and external binaries (like `ls`, `grep`, `sort`) in shell startup scripts can introduce several milliseconds of overhead, even if they seem fast. In high-performance environments, shell globbing is preferred for directory matching as it is handled internally by the shell.
**Action:** Avoid subshells in startup scripts whenever possible. Use `read -r` for file reading and shell globbing for file/directory matching to keep shell startup latency at a minimum.
