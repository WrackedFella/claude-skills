# D0080 Agent comments never write a literal `@claude` mention

- **Status:** Accepted, 2026-12-01.
- **Decision:**
  - `devflow:respond` forbids the literal `@claude` in any comment, reply or review body and says "a mention of Claude" instead.
  - `bash-guard` denies a headless `gh` command whose first line contains it.
- **Why:**
  - **The behaviour.** A thread's reply on moho #1349 quoted the mention and started an unintended `claude-comment.yml` run: that workflow matches the substring in any comment by an owner, member or collaborator, and agent comments post under the owner's token.
  - **Why prose plus a hook.** A headless run is guarded deterministically (D0002); a project thread outside Actions has no hook, so the skill rule carries it.
  - **Why not backticks.** A code span still contains the substring the workflow matches.
- **Evidence:** moho #1349 (reply 4760035728; the person's own trigger comment 7323113910); `tests/bash-guard.test.sh`.
- **Proof:** no run of `claude-comment.yml` starts from an agent-written comment.
- **Reopen when:** the workflow stops matching on the substring (for example a trigger phrase only a person types).
- **Related:** the same field test found `claude-comment.yml` left `restrict_untrusted_prs` on, so the run could not push; fixed in moho, not devflow.
