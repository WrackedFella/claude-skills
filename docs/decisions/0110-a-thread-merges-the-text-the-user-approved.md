# D0110 A thread merges text the user approved in it

- **Status:** Accepted, 2026-12-27 (the maintainer; moho #1646); amended by D0126 (approval of the wording, not the commit).
- **Decision:** a thread merges its own PR into `dev` once the user has approved that content in words in the thread and the required checks pass. It merges the commit the user was shown, so a later push needs a new approval, and comments with a link to the approving message. Every changed file is Markdown, and none is `CLAUDE.md`, under `.claude/` or `wiki/process/`, `_todo/WORKFLOW.md` or `_todo/_STANDARDS.md`.
- **Why:** a second approval by merging adds nothing when the wording was already approved. The exclusions keep the files that steer agents behind a person's merge.
- **Evidence:** moho #1646; `CLAUDE.md`, *Approved text*.
- **Limits:** the rule is an instruction that CI cannot check. Threads act on GitHub as the user, so no label or comment proves the approval.
- **Reopen when:** a thread merges content the user had not approved, or a text merge changes agent behavior.
