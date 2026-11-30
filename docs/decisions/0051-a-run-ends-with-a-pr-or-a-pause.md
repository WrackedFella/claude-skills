# D0051 A headless orchestrate run ends with an open PR or a pause

- **Status:** Accepted, 2026-11-29 (Justin's relay from the Engine line). Fallback amended by D0056 (a pause replaces `needs-human`).
- **Decision:** `step-check` requires a `ship` step: a main-loop `gh pr create` or `az repos pr create` call, not the ship skill's mention. A run that cannot ship must pause. On the second stop (`stop_hook_active`), a run with no PR and no pause gets a work-item comment and the `needs-human` label from the hook itself, unless a PR closing the item is already open. GitHub only; best effort.
- **Why:** moho #1071 and #1132 passed review, ended `success` with no PR and posted nothing. The Stop hook listed no ship step, and its second stop always went through silently.
- **Evidence:** the Engine line's trace of both runs; `scripts/step-check` before this change (required list ended at `review`); `tests/step-check.test.sh` cases for missing ship, skill-only, mention-only, open-PR and paused runs.
- **Sources:** project rule "a rule that must always hold belongs in a hook or gate script"; D0002 (step compliance is a hook); `operations.md` Headless runs ("never ends silently").
- **Reopen when:** a lane makes ship optional (D0012), or the hook's token cannot comment in a runner (then move the fallback to a workflow post-run step).
- **Port:** the .NET fork needs the same change; its Open PR operation is `az repos pr create`, already matched, but the fallback comment and label are GitHub-only there.
