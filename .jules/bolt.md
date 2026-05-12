# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [Shell Directory Check Bug]
**Learning:** In shell scripts, the check `[ -d "$_dir/bin" ]` will evaluate to true if `$_dir` is empty because it resolves to `[ -d "/bin" ]`, which exists on most systems. This can lead to incorrect PATH modifications and skipped fallbacks.
**Action:** Always check if the directory variable is non-empty (`[ -n "$_dir" ]`) before performing path-based existence checks.
