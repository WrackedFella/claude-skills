# D0090 The workflow pushes the work branch after the run, and bash-guard covers the denials field runs still made

- **Status:** Accepted, 2026-12-04 (Justin approved the follow-ups to D0059). Amends D0059.
- **Decision:**
  - The consumer's workflow pushes the checked-out work branch in an `if: always()` step after the agent, with the job's own `github.token` (never the default or base branch; a failed push is a warning). The Stop hook's push stays; it cannot be the only one.
  - `bash-guard` adds corrective denials for `cp` and `mv` (use `git mv`, Write, Edit), `rmdir`, `awk`, `bash <script>` (use the just recipe or the skill's plugin script), output redirection into a file (Write, Edit), and any path under `~/.claude/projects` (saved tool results are outside the working directories: re-run with a narrower selector). It fires under the same headless markers as `step-check` (D0089).
  - `step-check`'s hook log line names the builder modes its matcher saw (`modes seen: tests,implement,…`), so a "missing" report can be checked against the briefs.
  - Not changed: the required-step list. A pure move or split card (moho #1230, FPS-F28-02) has no red-green step, yet `step-check` requires tests, implement and challenge; the orchestrate skill has no exemption for it. Whether to add one (a card kind in the board header, read by the skill and the hook) is open.
- **Why:**
  - Run 47372164793 (#1203) ran 63 minutes; the hook's `git push` failed twice and its pause failed ("could not pause #1203"), while the workflow step, using the job token, paused the item. The action's token comes from an OIDC exchange; I believe it expires after an hour, but the log shows only the exchange. A run that stops after that loses its last commits.
  - Run 47375719763 (#1230) made 14 denials, 5 caught by `bash-guard`; the rest were `sed -n … >>`, `cp`, `mv`, `awk`, `bash scripts/check-comment-refs.sh` and `grep`/`Read` of tool-result files. Run 47372164793 added `rmdir`.
  - Runs 47409422776 (#1395) and 47375719763 listed steps as missing at the first stop. #1395's list shrank to `mutation` at the second stop: the block worked. #1230's list stayed `tests, implement, challenge` and the PR still shipped: a card the required list does not fit, not a matcher fault. The transcripts are not kept, so a matcher fault is not excluded; the new log line makes the next case checkable.
- **Evidence:** S97 (job logs of those four runs: Hook decisions sections, denial lists, push and pause failures, run durations); `tests/bash-guard.test.sh` and `tests/step-check.test.sh` cases.
- **Sources:** S97; D0059; D0089.
- **Reopen when:** a run that stops after minute 60 shows `post-run: pushed <branch>` failing too (then the token is not the cause), or a run that needs a move, copy or redirect keeps pausing on the denial (then the allow-list changes, not the guard).
- **Port:** the .NET fork needs the `bash-guard` and `step-check` changes; its pipeline's post-run push uses its own token and `TF_BUILD`.
