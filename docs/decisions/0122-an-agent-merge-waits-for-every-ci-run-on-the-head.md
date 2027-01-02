# D0122 An agent merge waits for every CI run on the head

- **Status:** Proposed, 2027-01-02 (moho PR #1904). Adds to D0017.
- **Decision:** the Merge step waits up to 40 minutes for each `ci.yml` run on the head, and does not merge while one is unfinished or failed. Of each event's runs the newest counts, and a cancelled or skipped run never does.
- **Why:** the ruleset requires the Linux checks alone, so a pull request could merge while its all-OS run (D0121) was still going or had failed.
- **Alternatives:** requiring the macOS and Windows checks in the ruleset was rejected: they run on no ordinary pull request into `dev`. Refusing without waiting was rejected: a run started by the job token raises no `workflow_run` event, so nothing would retry the merge (S108). A rule in `merge-eligibility.sh` was rejected: the Merge step runs the PR head's copy, so older branches would not be held.
- **Limits:** a run cancelled by hand does not block. The wait holds a runner and the pull request's review queue; the merge token lives an hour (S107).
- **Reopen when:** all-OS runs outlast the wait.
