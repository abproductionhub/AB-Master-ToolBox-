# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM Fast-Path Robustness]
**Learning:** Manually resolving NVM paths for a "fast-path" optimization is prone to edge cases: double 'v' in version strings, non-portable `sort -V` flags, and silent failures if shims are unset without successful resolution. Benchmarks must also verify command success to avoid false positives.
**Action:** Always strip leading 'v' from version aliases, check for GNU `sort` before using `-V`, ensure shims only unset on success or fallback to full load on failure, and verify command exit codes in performance benchmarks.
