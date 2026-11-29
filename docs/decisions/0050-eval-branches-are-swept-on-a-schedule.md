# D0050 Eval branches are swept on a schedule, not by hand

- **Status:** Proposed, 2026-11-29.
- **Decision:** moho's `branch-sweep.yml` deletes `eval/<label>/<ID>-r<n>` branches 7 days after their last commit, and `eval-base/<ID>` branches once no replay of that card remains. It skips branches that head an open PR and any sweep while an `orchestrate-eval.yml` run is in flight. Work branches (`claude/*`, `feat/*`) are not swept; the repository's delete-branch-on-merge setting (already on) removes merged ones.
- **Why:** `orchestrate-eval.yml` pushes one `eval-base/<ID>` and one `eval/<label>/<ID>-r<n>` per replay and documented "delete after scoring" as a manual step; 22 such branches had piled up (the oldest from 2026-10-29). Scoring (`eval-score.sh collect`) reads run logs, so only a `rereview` needs a branch. A per-run trap would delete branches a later `rereview` or resume still needs; an age rule does not. `eval-base/` branches keep their start commit's date, so they are judged by the replays that remain, not by age.
- **Evidence:** moho `orchestrate-eval.yml` (Base branch step, line ~175), `scripts/eval-score.sh collect`, `git ls-remote` listing of 2026-11-29, `gh api repos/WrackedFella/moho` (`delete_branch_on_merge: true`).
- **Reopen when:** a replay set is scored later than 7 days after its run, or rereviews need older branches (raise `days`).
