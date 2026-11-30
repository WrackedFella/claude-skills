# D0056 A headless run that cannot ship pauses, and a stop loses nothing

- **Status:** Accepted, 2026-11-30 (Justin's field-test relay from the Engine line). Amends D0051.
- **Decision:**
  - The Stop hook's fallback for a run with no PR and no pause is a pause: a `Paused: needs a human answer` comment (missing steps, denied commands, a `Resume` line) plus `agent-paused`. It replaces D0051's `needs-human`, so the existing `Resume` path restarts the run from its pushed branch.
  - The hook pushes the work branch at every stop of an orchestrate run (never the base or default branch) and writes each decision to the job summary.
  - The hook's block message lists the commands the run was denied so far.
  - `comment-audit` and `wiki` use one plain command per Bash call (`git merge-base` alone, then `git diff <sha>`), edit with Edit and write wiki proposals with Write. `operations.md` forbids `$(...)`, pipes, `&&`, `;`, `cd` and heredocs in skills and workers, and limits a denied command to one retry.
  - `orchestrate` commits and pushes after the comment audit, each review fix and each mutation test.
  - Companion change in the consumer's workflow (moho `claude.yml`): its post-run step pauses an issue that ended with no PR and no `agent-paused`, so the rule holds when the hook did not run.
- **Why:** moho #1071 ended `success` twice with no PR and no comment. Run 46308457025 (devflow `b974dbe`, which contains D0051) made 8 denied calls in `comment-audit` and `wiki` (`$(git merge-base ...)`, pipes, `sed -i && cargo fmt`, a heredoc writing `wiki/_proposals/ENG-F42-02.md`, `gh auth status`, an `echo` of env vars) and stopped after the heredoc; the item stayed `agent-ready`, and commits after the last push were lost with the runner. The hook left no trace in the job log, so whether it ran, blocked or fell through is unknown.
- **Evidence:** S51 (job log of that run: installed devflow SHA, prompt, denial list, result `success`, failing "Start PR review" step); `tests/step-check.test.sh` cases for the pause comment, denied-command listing and branch push.
- **Sources:** S51; project rule "a rule that must always hold belongs in a hook or gate script"; D0002; D0026 (a paused run resumes only on a `Resume` comment); D0051.
- **Reopen when:** the next headless run shows in its job summary that the hook ran (`step-check:` lines) and still ended without a PR or pause; then the workflow step becomes the primary mechanism.
- **Port:** the .NET fork needs the same skill and hook changes; its pause fallback comment is GitHub-only until it targets Azure DevOps.
