# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-20 - [NVM Lazy Loading First-Call Latency]
**Learning:** While basic lazy loading improves shell startup, the first call to a shimmed command still incurs the full NVM initialization cost (~220ms). This can be optimized by manually resolving the default Node path using pure shell logic.
**Action:** Implement a "fast-path" for NVM lazy loading that resolves aliases and updates `PATH` manually, reducing first-call latency to ~20ms. Use `sort -V` for version-aware resolution and provide fallbacks for portability.
