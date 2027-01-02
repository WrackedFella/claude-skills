# D0120 A headless review does not end without its review file

- **Status:** Accepted, 2027-01-02 (claude-skills #218).
- **Decision:**
  - A `Stop` hook, `review-check`, blocks a headless `/devflow:pr-review ... --out <file>` run (never a `--dry-run`) until `<file>` is a review that `pr-post --check` accepts, or `pr-facts` reported `stop skip` or `stop wait`.
  - It blocks up to `DEVFLOW_STOP_BLOCKS` times (default 3) and then lets the stop through. The caller's verdict check is unchanged: no review still fails the run.
  - It is its own script, not a branch of `step-check`, whose rules are orchestrate's required calls.
- **Why:** moho run 53229943609 (PR 1828, 2027-01-01 ET) ended `success` after 19 turns and 623 s with no review file. Only prose covered this (`operations.md`, *Headless runs*): the step hook applies to orchestrate alone. Two denied `grep` calls in the run were not the cause, since passing reviews carry the same denials. The model's last message was not logged, so which step it stopped at is unknown; a hook on the stop covers every clean early end.
- **Evidence:** the run's job log (`subtype: success`, `num_turns: 19`, `permission_denials_count: 2`); of 26 model reviews read from moho's newest 120 review runs, this was the only one with no verdict; `tests/review-check.test.sh`, whose invocation record was captured from Claude Code 2.1.358.
- **Sources:** S113; D0002; D0089; D0097.
- **Reopen when:** a run blocked three times still writes no review, or a review ends with no verdict with no `review-check` line in its job summary.
