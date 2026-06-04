# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [NVM Fast-path DX Regression]
**Learning:** Optimizing for speed by bypassing standard initialization (like NVM's `nvm.sh`) can accidentally skip critical developer experience features like shell completions (`bash_completion`).
**Action:** When implementing fast-path optimizations, explicitly verify that all user-facing shell features (completions, prompts, etc.) are either preserved or intentionally deferred with a clear path to activation.
