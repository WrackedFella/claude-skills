# D0111 Merging into `dev` needs a review verdict on the current head, and the review starts when CI completes

- **Status:** Accepted, 2026-12-19 (moho #1424, #1432, #1442; the status is required by the `dev` ruleset).
- **Decision:**
  - A `Review gate` commit status is required on every PR into `dev`: pending until the current head has a verdict, failed on a reject, passed on an approve or where no review is due. A push makes an earlier verdict stale.
  - A person overrides it with the `review-waived` label or an approving review.
  - The review starts from the green CI run, not from a job that waits for CI.
  - The gate triggers on `pull_request`, because GitHub's default policy refuses `pull_request_target` on a public repository.
- **Why:** a PR merged 13 minutes before its review rejected it, leaving 4 blockers on `dev`. Waiting for CI inside the review job held a runner for up to 45 minutes.
- **Evidence:** moho #1427 (the early merge); #1442 (every `pull_request_target` run ended in `startup_failure`); #1424.
- **Related:** D0095 (`pr-facts` ignores this status).
- **Reopen when:** PRs stick on pending or missing status often enough that people waive by habit.
