# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [NVM First-Call Latency]
**Learning:** Standard NVM lazy loading (sourcing `nvm.sh` on the first call) still imposes a 200ms-500ms delay on the first `node` or `npm` command.
**Action:** Implement a "fast path" that manually resolves the NVM default version and prepends its `bin` directory to `PATH` in pure shell, bypassing the heavy `nvm.sh` initialization for common commands.

## 2026-03-21 - [Repository Hygiene for Benchmarks]
**Learning:** Running Python-based benchmarks can generate binary artifacts (`__pycache__`) that shouldn't be committed.
**Action:** Always include a `.gitignore` covering Python cache files when adding Python tools to a repository.
