# D0095 `pr-facts` does not count the `Review gate` status as CI

- **Status:** Accepted, 2026-12-20 (hotfix: every moho review since the gate landed ended with `wait`).
- **Decision:** `pr-facts` always ignores a check or status named `Review gate`, as it already ignores the current workflow's own runs.
- **Why:** moho's `Review gate` commit status stays `pending` until the head has a verdict. `pr-facts` read it as a pending CI check, so the skill reported `wait`, posted nothing and the gate never cleared (moho #1446 to #1450, 2026-12-20).
- **Evidence:** moho run 50662858254 (4 turns, 21 s, no review); `tests/pr-facts.test.sh`.
- **Reopen when:** a project names its gate status differently; then pass `--ignore-check` from a setting.
