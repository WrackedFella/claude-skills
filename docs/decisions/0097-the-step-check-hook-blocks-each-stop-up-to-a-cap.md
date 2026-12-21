# D0097 The step-check hook blocks each stop until the steps are done, up to a cap

- **Status:** Accepted, 2026-12-21 (Engine relay on moho #1275). Amends D0002 and D0051.
- **Decision:**
  - `step-check --hook` blocks every stop of a headless orchestrate run with missing steps, up to `DEVFLOW_STOP_BLOCKS` blocks (default 3). The count is kept in a file keyed on the transcript path; `stop_hook_active` no longer ends the loop. The stop after the last block goes through and the hook pauses the item, as before.
  - If the counter file cannot be written, the hook falls back to one block (`stop_hook_active`).
  - `bash-guard` names the replacement for a shell read of a saved tool-result file (the Read tool with offset and limit) and for `cd … && git …` (`git -C <dir>`, or a path filter, no pipe). The orchestrate skill states both in its Bash rules.
- **Why:** moho run 50856105465 (#1275, devflow `main` at d303e61, 64 min, ~$10.6) ended `success` after the refactor, comment-audit and wiki steps, with `guard`, `review` and `ship` missing. The job log's hook lines show the hook ran: `stop 1` and `stop 2+` with those steps missing, so the model stopped again straight after the one block. The hook's own push and pause then failed (`gh` and `git` used the action's app token, which expires after one hour; the run lasted 64 min), and the workflow's post-run step paused the item. Thirteen denials, all read-only, sat in the run: `cd … && git diff` and `git diff | awk`, `tail` on a saved tool result, and one heredoc python call.
- **Evidence:** the run's job log (`Hook decisions` section, `permission_denials_count: 13`); `tests/step-check.test.sh` (block repeated to the cap, `DEVFLOW_STOP_BLOCKS`); `tests/bash-guard.test.sh`.
- **Sources:** S98; D0002; D0051; D0059; D0089; the project rule "a rule that must always hold belongs in a hook or a gate script".
- **Reopen when:** a run blocked three times still ends without the missing steps (then the steps, not the count, are the problem), or the Read tool is denied on saved tool-result files in a consumer's allow-list.
- **Port:** the .NET fork needs the same `step-check` change and guard messages.
