# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2025-05-15 - [Python Bytecode hygiene]
**Learning:** Running benchmark scripts generates `__pycache__` and `.pyc` files which should not be committed to the repository.
**Action:** Ensure `__pycache__` is removed before submission and maintain a `.gitignore` to prevent accidental inclusion of binary artifacts.
