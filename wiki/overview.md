# Overview

devflow is a spec-driven, test-first workflow in which humans approve specs and merge,
and agents implement behind deterministic gates. It is project-agnostic: everything
project-specific lives in the consumer's `CLAUDE.md` ([project contract](project-contract.md)).

## Principles

| Principle | Mechanism |
|---|---|
| Humans decide; checks and review gate merges | Skills and agents never merge, enable auto-merge, or push to the base branch. Feature approval is always human. A project may let its PR review workflow merge an agent PR after required checks and an agent sign-off; `main` promotions stay human ([D0016](../docs/decisions/0016-agents-may-merge.md), [D0017](../docs/decisions/0017-agent-merge-step.md)). |
| The spec is the issue | The published GitHub issue is the accepted spec; local files are drafts or working copies. The issue wins on disagreement. |
| Tests before code | The `builder` writes failing tests first and implements against them; a split item uses `test-writer` then one `implementer` per part. |
| Gates are not negotiable | No agent edits, skips or weakens a test or lint to get green. The project gate runs after every change set. |
| Independent judgment | Test review and final review run in fresh context (`test-critic`, `reviewer`) and never see the author's reasoning. PR review finders never see the PR text, and a refuter must reproduce every finding. |
| Cheapest capable model | Haiku for broad read-only sweeps, Sonnet for spec-driven work, Opus for judgment and review. Output the orchestrator judges (gate, tests, mutation) is never summarized by another agent. |
| Review points are switches | Each human pause is a setting in `CLAUDE.md`, so a project can move toward unattended runs one switch at a time. |

## Roles

| Role | Entry point | Owns |
|---|---|---|
| Business Analyst | `/devflow:business-analyst` | What and why: narrow scope, Gherkin acceptance criteria |
| Tech Lead | `/devflow:tech-lead` | How: tech spec, test map, gate class, ADRs |
| Refiner | `/devflow:refine` | Both of the above, headless, for one approved feature |
| Orchestrator | `/devflow:orchestrate` | Driving one ready work item to a PR |
| Workers | `devflow:*` agents | Bounded tasks delegated by the orchestrator; implementation may fan out to one `implementer` per disjoint part |

Role skills run in the main session and change its behavior for the rest of it. Worker
agents run in their own context and return a report.

## Flow

```
feature (human approves)
   │
   ▼
Business Analyst ──► cards: Gherkin acceptance criteria
   │
Tech Lead ────────► tech spec: design, out of scope, test map, gate class
   │                (refine does both headlessly)
   ▼
published issue  [Ready, Agent-eligible]  ◄── card review (switch)
   │
   ▼
Orchestrator
   1 intake and claim
   2 failing tests ──► domain-test review (switch: human | test-critic | none)
   3 implementation (the builder, or one implementer per disjoint part, then merge + gate)
   4 adversarial challenges as tests (≤2 rounds)
   5 refactor under green + /simplify
   6 mutation testing
   7 comment audit
   8 wiki
   9 full-platform CI (if platform-sensitive)
  10 acceptance review against the running app (switch, ≤2 rounds)
  11 independent review (≤2 rounds)
  12 ship ──► PR into base branch
   │
   ▼
review and merge (human, or the project's PR review workflow for eligible agent PRs)
```

Planning detail: [Planning](planning.md). Pipeline detail: [Orchestration](orchestration.md).

## Human review points

| Point | Setting | Values | Effect when relaxed |
|---|---|---|---|
| Feature approval | none | always human | n/a |
| Card review | `Card review` | `required` (default), `domain`, `not required` | BA and Tech Lead publish cards themselves; the Tech Lead, `refine` and `publish` label cards that pass the [promotion checks](planning.md#6-promotion) `agent-ready`. `domain`: only cards that count as glue (gate class `glue`, no Footprint path under a domain glob) are labeled; domain cards wait for a person |
| Domain-test review | `Domain-test review` | `required` (default), `agent`, `not required` | `agent`: `test-critic` reviews tests, no pause. `not required`: continue and flag the tests in the PR |
| PR approval | `PR approval` | `off` (default), `agent` | `agent`: a `pr-review` verdict of `approve` with `Sign-off: agent` is submitted as a forge approval; the human merges on it instead of reading the diff. Needs a base branch that dismisses stale approvals on push. `Sign-off: human` and `Route: human` still go to a person |
| PR merge | project setting (`PR_AUTOMERGE` in moho) | human by default; `main` promotions always human | The project's PR review workflow merges an eligible agent PR pinned to the reviewed SHA |

Items with gate class `glue` never pause for test review.

A diff over the size limit goes to a person unless CI waives it (light tier) or
`Sharded review` reads it in parts; a large change to a shared interface or a persisted
format goes to a person either way ([pr-review](skills.md#6-pr-review)).

## Unattended runs

The same skills run in an interactive session, a cloud thread or CI. Rules that apply
when no person is attached:

- Subagents run in the foreground; the run ends when the orchestrator stops, and a
  background subagent would die with it.
- Questions become issue comments followed by a stop (`refine`, intake failures).
- Work is pushed after every commit so a fresh clone can resume.
- A run ends with an open PR or a pause, never neither. A red or unrun gate at ship
  is a pause.
- An unreachable project board is skipped, not worked around ([Board](board.md#unreachable-board)).

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| Quality over cost | [D0001](../docs/decisions/0001-quality-before-cost.md) |
| Agents may merge; how the merge is made safe | [D0016](../docs/decisions/0016-agents-may-merge.md), [D0017](../docs/decisions/0017-agent-merge-step.md) |
| One builder under a test guard | [D0006](../docs/decisions/0006-builder-fold.md), [D0019](../docs/decisions/0019-fix-loop-under-test-guard.md) |
| The orchestrator runs on Sonnet | [D0003](../docs/decisions/0003-orchestrator-on-sonnet.md) |
| Mandatory steps are a hook, not prose | [D0002](../docs/decisions/0002-step-compliance-is-a-hook.md), [D0097](../docs/decisions/0097-the-step-check-hook-blocks-each-stop-up-to-a-cap.md) |
| A run ends with a PR or a pause | [D0051](../docs/decisions/0051-a-run-ends-with-a-pr-or-a-pause.md), [D0056](../docs/decisions/0056-headless-runs-pause-instead-of-ending-silently.md), [D0076](../docs/decisions/0076-a-red-or-unrun-gate-at-ship-is-a-pause.md) |
