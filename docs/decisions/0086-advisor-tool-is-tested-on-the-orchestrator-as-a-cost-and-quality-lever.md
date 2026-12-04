# D0086 The advisor tool is tested on the orchestrator as a cost and quality lever

- **Status:** Planned, 2026-12-04 (Justin: test it in eval). Runs in the next release's eval set; moho `_todo/WORKFLOW.md` Todo carries the item.
- **Decision:** After the release set is scored, one extra replay set, `eval:standard`, compares the orchestrator on Sonnet with no advisor against Sonnet with an Opus advisor (`--advisor`), builder unchanged. The advisor is adopted only if pass count is not lower and either cost is not higher or defect rejects fall. It is not tried on `pr-review`.
- **Why:**
  - **It targets the known failure.** The orchestrator skipped mandatory steps on Sonnet (D0002, 3/18 compliant) and was cured by a hook; the advisor is called "before declaring a task complete" and receives the whole conversation (S87), a cheaper check than D0003's rejected Opus orchestrator (7(-8)/20 passes at 2.4x cost).
  - **It leaves roles alone.** Same skills, hooks and gates; one launch flag.
  - **Unknowns decide cost.** The page says it requires the Anthropic API yet is "available to both subscription and API-billed accounts", and that Fable as advisor may bill usage credits; Actions here run on an OAuth token (S87). Whether `claude-code-action` passes `--advisor` is unchecked.
- **Evidence:** D0003, D0006, D0081. At the D0081 noise floor a 10-replay set cannot show a pass gain under 3 of 10, so the test can only reject on a large loss or confirm a large gain; cost is the likelier signal.
- **Sources:** S87.
- **Reopen when:** advisor billing changes, a replay shows step skips with the hook on, or the pass-rate noise floor tightens.
