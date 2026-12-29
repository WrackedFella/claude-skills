# D0118 No pre-PR review finding is left open, and fixes are re-checked

- **Status:** Accepted, 2026-12-29 (claude-skills #212). Keeps [D0005](0005-step-11-reviewer.md): step 11 stays `devflow:reviewer`.
- **Decision:**
  - `devflow:reviewer` marks each finding `fix` or `ask`. Orchestrate step 11 ends each one fixed, asked (a pause) or withdrawn by the reviewer. None is shipped as a known issue.
  - Every fix or dispute is re-checked by a new reviewer call (`Mode: re-check`), which also reads the changes since the last review. At most 2 fix rounds; a finding still open is asked.
  - `step-check` counts the review only when it follows the last builder or worker change.
  - `respond` runs the same re-check before it pushes code or test changes; what needs a person is a `Declined` reply.
- **Why:** on moho, 2026-12-21 to 27, 28 rejects on 17 PRs: the pre-PR reviewer was the earliest step that could have caught 13. About 9 rejects trace to a finding left in place or a last fix nobody read; in 4 the PR body already named the defect later rejected. Step 11 fixed only "material findings" and re-reviewed only a "non-trivial" fix.
- **Why the reviewer withdraws, not the author:** the author of a change is the party least able to judge a finding against it.
- **Cost:** one more Opus call on a run or fix round with findings, and a pause where a question would have shipped in the PR. A rejected PR that needs a person waited a median 15 h to merge, against 77 min for one an agent fixed.
- **Not done:** `pr-review` as a dry run at step 11 (claude-skills #86, not pursued); widening what the reviewer checks to the project's ADR directory (spec-time ADR checks are separate work).
- **Eval:** intent quality, one set shared with the spec-time checks, run after both are on `dev`. Read with D0005's caveat: step 11 and the grader share a rubric, so weigh gate, reference tests and minutes too.
- **Evidence:** S109.
- **Sources:** S109; D0005; D0002.
- **Reopen when:** rejects `devflow:reviewer` could have caught do not fall, or pauses from `ask` findings cost more waiting than the rejects they replace.
- **Port:** the .NET fork needs the same step 11, `respond`, reviewer and `step-check` changes.
