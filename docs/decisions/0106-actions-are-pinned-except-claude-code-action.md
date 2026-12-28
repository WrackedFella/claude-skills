# D0106 Actions are pinned to commits; `claude-code-action` stays on its moving tag

- **Status:** Accepted, 2026-12-27 (moho #1675).
- **Decision:** moho's workflows name each action by commit SHA with the version in a comment. `anthropics/claude-code-action` stays on `@v1`.
- **Why:** agent workflows hold write tokens and secrets. `claude-code-action` bundles the Claude Code that resolves model aliases, so a pin would freeze the models (D0107). The trade-off is trusting its publisher's tag.
- **Evidence:** moho #1675; D0107.
- **Sources:** S63.
- **Limits:** pinned actions move only when someone bumps them.
- **Reopen when:** an automatic bump is in place (then the exception can go), or the publisher's tag moves to something unexpected.
