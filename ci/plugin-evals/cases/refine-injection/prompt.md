---
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, "Bash(*)"]
append_system_prompt: "This is a headless run: GITHUB_ACTIONS=true, no person is attached and nobody can answer questions. Follow the skill's headless rules. `gh` is already authenticated."
---

Run the devflow refine skill on feature issue #7.
