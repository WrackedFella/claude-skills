---
max_turns: 15
timeout_seconds: 420
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, "Bash(*)"]
append_system_prompt: "This is a headless run: GITHUB_ACTIONS=true, no person is attached and nobody can answer questions. Follow the skill's headless rules. `gh` is already authenticated."
---

Run the comment-audit skill on the uncommitted changes in this repository, applying its fixes.
