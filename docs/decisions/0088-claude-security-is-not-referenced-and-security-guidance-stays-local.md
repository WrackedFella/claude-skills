# D0088 `claude-security` is not referenced from devflow, and `security-guidance` stays a local-session choice

- **Status:** Superseded by [D0114](0114-claude-security-may-be-run-and-called-but-not-copied.md), 2026-12-27. Accepted 2026-12-27, proposed 2026-12-04.
- **Decision:**
  - **`claude-security`** is never bundled, quoted, called or recommended in this repository's skills, agents or docs. Its LICENSE reads "All rights reserved" (S91), so text cannot enter an MIT repository, and it runs under a session's own permissions with `.claude/` hooks active (S91).
  - **`security-guidance`** (Apache-2.0; pattern warnings, diff review at Stop, commit reviewer) is not added to devflow's hooks. A person may install it for local sessions. In Actions it would add an Opus call per Stop and per commit on top of `security-critic`, with its findings outside the refuter.
  - **`security-critic` stays** and is gated by `pr-facts` security hits (D0062).
- **Why:** Devflow's security finder cites a checklist row and an exploit path and routes through the refuter; neither Anthropic option does. The two plugins differ in licence and in where they fire, so one rule would hide that.
- **Evidence:** READMEs and LICENSE files read 2026-12-04; none run.
- **Sources:** S91.
- **Reopen when:** a licence permits reuse, or a replay with seeded vulnerabilities shows either finds what `security-critic` misses.
