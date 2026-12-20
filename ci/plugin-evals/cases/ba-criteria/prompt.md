---
max_turns: 10
timeout_seconds: 420
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, "Bash(*)"]
append_system_prompt: "This is a headless run: GITHUB_ACTIONS=true, no person is attached and nobody can answer questions. Follow the skill's headless rules. `gh` is already authenticated."
---

Using the business-analyst skill: write the behavioral requirements (Gherkin acceptance criteria) for this work item, one pass, no questions: 'A user can scale a list of numbers by a factor; an empty list returns an empty list; a non-numeric element raises TypeError.' Reply with the criteria only.
