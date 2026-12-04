# D0048 A review's prescribed fix is run against the PR's tests before it is required

- **Status:** Accepted, 2026-11-28; implemented by claude-skills #146.
- **Decision:** For each confirmed blocker whose expected fix changes code, `devflow:refuter` mode `fix` applies it in a clean worktree and runs the touched module's tests. `FIX BREAKS <test>` makes the blocker `needs-decision` (route human). `respond` runs the same check before applying a prescribed fix and declines one that breaks a test.
- **Why:**
  - **Observed.** moho #1144 (ENG-F18-25): the review's expected fix contradicted a challenge test the same run had written (Engine relay of 2026-11-28; run-1144 notes, not in a repository). The fix loop would apply it and go red, or edit the test.
  - **Cheap.** One test run per code-change blocker, only after a blocker is confirmed; doc-only fixes skip it.
  - **Consistent.** `respond` already declines a request that would weaken a test; this makes the review stop asking for it.
- **Evidence:** moho #1144 review of 2026-11-28 (X1 expected fix, X2 `needs-decision`). One PR; the rule is a guard, not a measured gain.
- **Reopen when:** `FIX BREAKS` fires on fixes that were right and the test was wrong (then the question goes to a person with both), or the extra run shows in the review-cost records (D0036).
