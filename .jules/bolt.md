# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-20 - [Eliminating Lazy-Load "First-Call" Penalty]
**Learning:** Traditional lazy-loading via shims successfully keeps shell startup fast but defers the heavy initialization cost (e.g., sourcing `nvm.sh`) to the first time a shimmed command is run. For NVM, this adds ~250ms of latency to the first `node` or `npm` call in this environment.
**Action:** Implement a "fast-path" that manually resolves the default version's binary directory and injects it into the `PATH` during shell startup. This provides native execution speed immediately without sacrificing shell startup performance (~16ms total for first call vs ~280ms).
