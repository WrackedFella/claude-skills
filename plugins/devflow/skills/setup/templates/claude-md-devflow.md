## devflow

Settings read by the devflow plugin ([project contract](https://github.com/WrackedFella/claude-skills/blob/main/wiki/project-contract.md)). Written by `/devflow:setup`; this section and the files listed under human-only paths need a code owner's review.

- **Base branch:** `{{base_branch}}`. Branch `<type>/<ID>-<slug>`, PR into `{{base_branch}}`. No skill merges.
- **Gate command:** `{{gate_command}}`
- **Stop gate:** `on` (devflow's Stop hook runs the gate above before a session may finish with changed source; a second stop after a block goes through).
- **Mutation command:** `{{mutation_command}}`
- **Domain-logic paths:**
{{domain_logic_paths}}
- **Human-only paths:**
{{human_only_paths}}
- **Security paths:**
{{security_paths}}
- **Planning index and standards:** {{planning_standards}}
- **Docs directory:** `{{docs_directory}}`
- **Standards:** `{{standards}}`
- **Human review points:** `Card review: {{card_review}}`, `Estimate review: {{estimate_review}}`, `Domain-test review: {{domain_test_review}}`.

Permission rules in `.claude/settings.json` are defense in depth, not the control. They match by prefix, so a deny on a destructive command is bypassable (`rm -r -f` for `rm -rf`) and an allow on `git diff *` also allows `git diff --output=<file>`. A `Read` deny blocks the Read tool, not `cat` in a shell. The real enforcement is `.github/CODEOWNERS` with code-owner review required on the base branch, and keeping secrets out of the working tree.

Files written by `/devflow:setup` are listed in `.claude/devflow-setup.json`.
