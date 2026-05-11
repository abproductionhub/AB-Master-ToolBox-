# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-20 - [NVM First-Call Optimization]
**Learning:** Even with lazy loading, the first call to a Node command can be slow (~250ms) because sourcing `nvm.sh` is expensive. A pure shell fast-path that manually resolves the default version and prepends it to PATH can reduce this to ~15-30ms.
**Action:** Implement a fast-path in lazy loaders that manually resolves versions before falling back to the full tool initialization.
