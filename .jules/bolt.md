# Bolt's Journal

## 2026-03-20 - [NVM Startup Overhead]
**Learning:** NVM (Node Version Manager) can add significant overhead to shell startup (approx. 250ms in this environment) when sourced synchronously in `~/.profile` or `~/.bashrc`.
**Action:** Use lazy loading for NVM by defining shims for `node`, `npm`, `nvm`, etc., that only source `nvm.sh` upon the first execution of these commands.

## 2026-03-21 - [Optimizing First-Call Latency in Lazy Loaders]
**Learning:** Standard lazy loading for NVM reduces shell startup time but shifts the ~250ms latency to the *first* call of `node` or `npm`. This can be optimized by manually resolving the `default` NVM version and prepending its `bin` path to `PATH` during shell initialization. This "fast-path" takes <10ms and reduces first-call latency by ~90%.
**Action:** Implement a fast-path that resolves NVM aliases (handling nesting) and prepends the version's `bin` to `PATH` while maintaining shims for full environment loading on demand. Use the `command` keyword to bypass shims safely, as `command -v` can be unreliable for checking external binary existence in some shells when a function with the same name exists.
