# D0053 A conflict is not a review blocker, and a merge of `dev` that adds nothing keeps its verdict

- **Status:** Accepted, 2026-11-29 (Justin approved the plan).
- **Decision:**
  - `pr-review` never reports "merge conflict with the base" as a blocker; `conflicts.yml` owns it (D0031). A conflicted head is skipped before any model call, as a head with red CI is.
  - `scripts/pr-facts` computes a patch-id of the PR's own change (`git diff origin/dev HEAD`, which a merge of `dev` leaves unchanged, since the head already contains `dev`; a conflict resolution changes it). When the head differs from the last reviewed head and the patch-id is equal, the review is not rerun: the verdict carries to the new head, recorded in a comment, and the merge gate reads the carried verdict. When it differs, the review reads only the hunks changed since the last reviewed head, as later rounds do (D0019).
- **Why:** a clean merge of `dev` changes the head SHA and nothing the review judged; the review is keyed to the SHA because the merge is SHA-pinned (D0017), so each merge today restarts review and CI. A conflict is mechanical, found by a REST read, and `conflicts.yml` already resolves it; a model review of a head that cannot merge costs a round and `Route: fix` sends it to `respond`.
- **Evidence:** PR #1165 review 3 ($0.48, head `54239bd`, X5 "Merge conflict with the base branch"). 8 of 41 agent PRs and 13 of 57 thread PRs took a `dev` merge. See D0052.
- **Risk:** a `dev` change that is clean textually but breaks the PR semantically. Push CI on `dev` and the PR's own CI on the new head still run; required checks are non-strict, so this is the same exposure as today's clean-but-stale PRs (conflicts.yml header).
- **Reopen when:** a carried verdict merges a PR that breaks `dev`.
