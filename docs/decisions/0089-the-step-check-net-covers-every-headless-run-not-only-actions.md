# D0089 The `step-check` Stop hook enforces in every headless run, not only in Actions

- **Status:** Accepted, 2026-12-04 (Justin; issue relayed from the .NET fork). Amends D0002 and D0056.
- **Decision:**
  - `step-check --hook` enforces when the run is headless: `GITHUB_ACTIONS=true`, `TF_BUILD=True`, a `claude -p` run (`CLAUDE_CODE_ENTRYPOINT=sdk-cli`), or `DEVFLOW_HEADLESS=true`, an opt-in for any other unattended runner. Attended sessions (interactive CLI, project threads) are unchanged.
  - The "continue after a skill returns" rule stays in the skill and `operations.md` only. A hook that injects it was not chosen: it is a prompt line, and the failure is a prompt line failing.
  - Release-set results measure skill plus hook plus the eval's appended "never end your turn with a status message" line. A "pass rate held" is not the skill's own reliability.
- **Why:**
  - A fork eval (Sonnet orchestrator, medium effort, hook off, no appended line) ended 2 of 8 clean runs on `/simplify`'s report: no mutation, audit, review or PR, and no pause.
  - Actions replays and production rescue such a run twice over (the hook, the appended line), so the sets never showed it. Local `claude -p` and other non-Actions headless runs had neither.
  - Enforcement belongs in a hook, not in prose.
- **Evidence:** S93; `tests/step-check.test.sh` cases for each headless marker and for an attended session.
- **Sources:** S93.
- **Open:** the skill-alone rate is unmeasured here (a hook-off, no-appended-line replay set); the fork's rate is 2 of 8 on one fixture. Measure it in a release set before relying on the skill text alone, and verify `sdk-cli` is what `claude -p` sets in the installed CLI version.
- **Reopen when:** the skill-alone rate is measured and nonzero while the hook is the only net, or a headless runner sets none of the markers.
