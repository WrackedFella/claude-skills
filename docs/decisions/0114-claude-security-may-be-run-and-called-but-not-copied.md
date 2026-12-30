# D0114 `claude-security` may be run and called, but none of it is copied here; `security-guidance` stays a local-session choice

- **Status:** Accepted, 2026-12-27 (the maintainer). Supersedes [D0088](0088-claude-security-is-not-referenced-and-security-guidance-stays-local.md).
- **Decision:**
  - **`claude-security`:** a person may run it, and devflow may later call it as an optional step when it is installed. devflow may name and recommend it. Whether to include a step is open until the plugin has been tried on pull requests in a test repository.
  - **No copying:** none of its text, prompts, agents or scripts is copied or reworded into this repository, which is MIT.
  - **`security-guidance`** (Apache-2.0; pattern warnings, diff review at Stop, commit reviewer) is not added to devflow's hooks. A person may install it for local sessions. In Actions it would add an Opus call per Stop and per commit on top of `security-critic`, with its findings outside the refuter.
  - **`security-critic` stays** and is gated by `pr-facts` security hits (D0062).
- **Why:** the licence restricts redistribution, not use: it grants installing, running and modifying the plugin for internal use with Claude Code, and its README presents it for code you own. D0088's ban on calling or mentioning it was wider than the licence needs.
- **Evidence:** the plugin's LICENSE, README and CI guide (S91).
- **Sources:** S91.
- **Limits:** a scan in a session runs under that session's permissions, with the repository's settings and hooks applying. The CI guide warns that a review or job summary on a public repository can disclose a live vulnerability.
- **Reopen when:** the trial on pull requests is done (then include it as a step or not), or the licence changes.
