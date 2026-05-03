# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-05-03 - [NVM First-Call Latency]
**Learning:** While lazy loading NVM solves shell startup overhead, the first execution of a Node command still incurs a ~300ms-500ms penalty because it sources the full `nvm.sh`. This can be optimized by implementing a "fast-path" that manually resolves the NVM default alias and prepends the `bin` directory to the `PATH`.
**Action:** Implement manual path resolution for NVM default versions to bypass heavy script sourcing for common commands like `node`, `npm`, and `pnpm`.
