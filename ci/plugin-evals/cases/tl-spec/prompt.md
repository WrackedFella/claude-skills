---
max_turns: 15
timeout_seconds: 420
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, "Bash(*)"]
append_system_prompt: "This is a headless run: GITHUB_ACTIONS=true, no person is attached and nobody can answer questions. Follow the skill's headless rules. `gh` is already authenticated."
---

Using the tech-lead skill: spec this work item in place, one pass, no questions: 'Add scale(values, factor) to calc.py: returns each value times the factor; empty list gives empty list; non-numeric raises TypeError.' Reply with the tech spec only.
