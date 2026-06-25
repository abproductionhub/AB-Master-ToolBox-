# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-31 - [Fast-path NVM Resolution]
**Learning:** Sourcing the full `nvm.sh` script is the primary bottleneck (~250ms) for the first Node command in a lazy-loaded setup. Manual resolution of the `default` alias by reading `$NVM_DIR/alias/default` and finding the corresponding directory in `$NVM_DIR/versions/node/` is significantly faster (~20ms).
**Action:** Implement a "fast-path" in NVM shims to manually resolve the default Node version and update `PATH` directly, while maintaining a fallback to full sourcing for management commands or resolution failures.
