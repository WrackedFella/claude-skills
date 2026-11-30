# Planning standards

What devflow's planning skills (business-analyst, tech-lead, refine, publish) leave to the project. The issue fields themselves follow devflow's publish rules; this file does not repeat them. A human-only path.

## IDs and drafts

- Features are `{{id_prefix}}-F<n>`; cards are `{{id_prefix}}-F<n>-<NN>`, and a card issue's title starts with `[<card ID>]`.
- Drafts are written under `{{drafts_path}}` while a feature is planned, and deleted once their issue is published. The published issue is the complete spec.

## Writing rules

- Terse; a card is not a design doc. Cut narration, draft history and file:line citations (they rot; name types and modules instead).
- A card over about 100 lines is two cards. A feature stays a gate: summary, exit criteria, scope and an item table.
- Name features and cards after the behavior delivered ("Invoices show the tax breakdown"), not the component touched. A feature is a vertical slice: something observable when finished.

## Definition of done (shared; don't repeat per card)

- The gate passes: `{{gate_command}}`.
- Agent-written tests survive mutation testing on the changed domain-logic code.
- `/devflow:comment-audit` ran on the diff.
- `/devflow:wiki` ran on the diff: the PR lists the pages updated or says none were needed.
- Manual verification is done for anything observable.
- Deviations from the spec are an issue comment; scope changes edit the issue.
