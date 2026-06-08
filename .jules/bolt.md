# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-Path DX vs Speed]
**Learning:** Bypassing full NVM initialization for speed (reducing ~250ms to ~20ms) can lead to a functional regression where shell completions are missing. Sourcing `bash_completion` in the fast-path adds about 15-20ms but preserves critical developer experience.
**Action:** When implementing fast-paths that bypass environment initialization, explicitly identify and restore critical DX features like shell completion, even if it adds a small measurable overhead.
