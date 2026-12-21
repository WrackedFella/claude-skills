# D0096 `pr-post` retries a forge 5xx and keeps an unposted review

- **Status:** Accepted, 2026-12-21 (deferrable: ships with the next release; one transient fault, no broad failure).
- **Decision:** `pr-post` retries a `HTTP 5xx` from the review POST with backoff (`PR_POST_BACKOFF`, default 5, 15, 45 s) and never downgrades the event on one. When the post still fails it prints the review payload to the log and appends it to `GITHUB_STEP_SUMMARY`, then exits 1. A 4xx refusal keeps the existing one-time retry as `COMMENT`.
- **Why:** the review file lives only on the runner. A single 502 lost a finished Opus review and forced a second model run (moho #1462, run 50845706718).
- **Not covered:** the workflow should upload the file as an artifact and set the `Review gate` status on a post failure; that is moho's `pr-review.yml`. A 502 can occur after the forge stored the review, so a re-post may duplicate it.
- **Reopen when:** retries mask a persistent outage, or duplicates appear.
