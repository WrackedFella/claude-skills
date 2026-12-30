# D0107 Each role uses the latest released model of its family

- **Status:** Accepted, 2026-12-25 (the maintainer; moho #1515).
- **Decision:** instructions, workflows and agents name a model family (`opus`, `sonnet`), never a version. Run records still name the exact model used. A surface that accepts no alias is bumped by hand when a new model ships.
- **Why:** a pinned version goes stale without anyone noticing.
- **Evidence:** dry runs of four already-reviewed PRs on Opus 5.6 against the recorded Opus 5.5 reviews gave the same approve or reject on all four, missed one earlier blocker on one, and cost 1.6 to 3.3 times as much, with tool versions also differing (moho #1515).
- **Limits:** an alias resolves through the Claude Code bundled in `claude-code-action`, so a new model arrives with the action's next release. The maintainer chose to wait rather than install a newer Claude Code in each workflow.
- **Reopen when:** a new model lowers review recall or raises cost beyond what the eval noise floor (D0081) explains.
