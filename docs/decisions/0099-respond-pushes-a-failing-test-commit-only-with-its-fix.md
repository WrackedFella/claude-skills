# D0099 `respond` pushes a failing-test commit only with its fix

- **Status:** Accepted, 2026-12-26. Amends the push-after-every-commit headless rule.
- **Decision:** `respond` keeps the test-first pair of commits and pushes them together. A test commit whose fix does not come is reverted before any other push. `operations.md` *Headless runs* names this as the one exception to pushing after every commit.
- **Why:** on moho #1498 the review fix job pushed the failing test for blocker X1 alone (0f50d124). CI failed on it, a CI-fix job used round 1 of 2 and fixed the same blocker (797ea26c) while the review fix job was still working, which then fixed it again (84cce4aa). The headless push rule contradicted `respond`'s "never push red".
- **Cost:** a runner lost between the two commits loses the test; the finding and its test stay in the review.
- **Not done:** skipping in the consumer's CI-fix workflow by commit message or author, which would also skip real failures; `[skip ci]` on the test commit, which a squash merge can carry to the base branch.
- **Evidence:** S100.
- **Sources:** S100; D0079; D0098.
- **Reopen when:** a CI-fix round again starts on a head that a `respond` run pushed red.
