# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path Optimization & PR Hygiene]
**Learning:** While lazy loading improves shell startup, the *first* call to a Node command still incurs the full NVM load cost (~250ms). A "fast-path" can manually resolve the Node binary path from aliases to reduce this to ~25ms. Also, running Python benchmarks can generate `__pycache__` directories which must be cleaned up to avoid committing binary artifacts.
**Action:** Implement alias-aware manual version resolution in the lazy loader. Always run `rm -rf scripts/__pycache__` before submitting. Keep shell scripts under 50 lines for better maintainability and focused optimizations.
