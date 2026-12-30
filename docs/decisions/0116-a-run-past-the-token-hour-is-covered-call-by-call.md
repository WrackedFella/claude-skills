# D0116 A run past the token's hour is covered call by call, not by a longer token

- **Status:** Accepted, 2026-12-28. Extends D0061 and D0115.
- **Decision:**
  - No credential given to a model step is made longer-lived or wider.
  - What a run still needs after the hour is either read earlier and kept, or recorded and done after the run by a deterministic step with its own token.
  - In moho, a `gh` stand-in (`scripts/gh-shim.sh`) serves a work item already read when the same read fails on the expired token, and records a failed pause comment for `scripts/post-run-pause.sh`.
- **Why:** A GitHub App installation token expires after one hour (S107), and minting another needs the App's private key on the agent's runner. The job's `GITHUB_TOKEN` lasts as long as the job (S108), but in the jobs that run a model it can write statuses or dispatch workflows, and a pull request it opens or pushes waits for approval before CI runs (S108). A review's late read of the work item failed (S106).
- **Not covered:** a read never made before the hour; other reads; a `respond` or CI-fix step that itself runs past an hour.
- **Evidence:** moho `scripts/fixtures/post-run-pr/test.sh`. Not yet seen in a run past an hour.
- **Sources:** S106, S107, S108.
- **Reopen when:** a run past an hour fails on a call this does not cover. The next step for reviews is a separate model job with a read-only job token.
