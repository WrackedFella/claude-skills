# D0112 The workflow finishes what a run over the token's hour could not

- **Status:** Accepted, 2026-12-27 (moho #1629, #1630, #1649).
- **Decision:**
  - A run's late commits are pushed after the session with the reviewer App's token, so CI starts on them without a person's approval.
  - When a run finished its steps and only `gh pr create` failed, the workflow opens the PR with the run's own title and description. Every other run with no PR pauses as before (D0051).
  - A run whose PR already merged is not paused.
- **Why:** the action's GitHub token expires after an hour, so long runs lost their push, their PR or their CI start through no fault of their work.
- **Evidence:** CI left as `action_required` on moho #1576 and #1597; #1543 stopped without trying to open its PR; #1439 paused after its PR had merged.
- **Related:** D0090, D0098.
- **Limits:** opening the PR uses the token exchange `claude-code-action` makes for itself, which is undocumented; if it changes, the run pauses as it did before.
- **Reopen when:** the action's token outlives a run, or the exchange stops working.
