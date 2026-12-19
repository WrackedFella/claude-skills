# D0093 A gate-list addition and a Cargo change with no new external package are not Sign-off triggers

- **Status:** Accepted, 2026-12-19 (Justin approved on the coordinator's proposal).
- **Decision:**
  - `pr-facts` reads a project setting `Append-only paths`. A changed file that matches it and deletes no line (numstat deletions 0) is not a gate-configuration trigger. A deleted or edited line, or any other gate file, still is.
  - A Cargo change raises no dependency trigger when every dependency path is `Cargo.toml` or `Cargo.lock`, `Cargo.lock` changed, and no package with a `registry+` or `git+` source appears in it that the base lock lacked (name, version and source compared). A new crate, a version bump, a `[patch]` to another source, an unreadable lockfile, any other manifest or lockfile keeps the trigger. The result is `dep_exempt` in the facts.
  - moho's `merge-eligibility.sh` applies both rules to its deny paths the same way (moho PR, same change), reading `Append-only paths` from `CLAUDE.md`.
- **Why:**
  - moho agent PRs since 2026-11-25: 8 of 44 `Sign-off: human` reviews were a `scripts/sim-math.txt` addition (5 had no other trigger); 9 were `Cargo.toml` or `Cargo.lock` (several a dev-dependency on a crate already locked, #1118 and #1328). A person had nothing to decide in them.
  - An added line in a gate list only widens what the gate checks. A deletion could weaken it, so it stays human. The `Deny` check is a required check on `dev` and still covers licenses and advisories on every locked package.
- **Accepted risk:** a Cargo feature flag enabled on a locked crate changes no package line, so it passes; `Deny` and the gate run on it.
- **Evidence:** moho reviews 2026-11-25 to 2026-12-19 (#1029, #1033, #1034, #1059, #1233, #1118, #1328); `tests/pr-facts.test.sh`.
- **Reopen when:** an exempt change merges and a person would have stopped it.
