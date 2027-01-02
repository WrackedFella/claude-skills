# Planning

Planning turns an approved feature into published, agent-ready work items (cards).
It follows the planning standards the consuming project names in its `CLAUDE.md`
(file locations, ID format, card template, statuses).

## 1 Features and cards

- A **feature** is the smallest deliverable that moves toward the end state and works
  end to end. It carries the end state, exit criteria, scope, decisions, deferred scope
  and an item table. Approval publishes it as a parent issue labeled `feature`.
- A **card** is one vertical slice named after the behavior it delivers, sized to one
  reviewable PR. Its body holds acceptance criteria and a tech spec.
- Features come first: cards are not cut until the feature is approved.

## 2 Business Analyst (`/devflow:business-analyst`)

Owns what and why; never names packages, modules, types, algorithms or paths. Given an
existing issue number, it writes the criteria into that issue.

1. **Understand the end state.** Reads vision, design and roadmap; states the long-term
   goal and where the feature fits. Walks concrete use cases and asks direction-setting
   questions first (forks that are expensive to reverse), one at a time, with a
   proposed default and what each answer costs or rules out.
2. **Negotiate the increment.** Proposes the smallest cut and defends it; every
   addition must be argued in. Prefers a walking skeleton to finishing one layer.
   Creep (polish, configurability, speculative generality) is named and deferred; every
   deferral is recorded with a reason. The user's call is final once the cost is stated.
3. **Slice into work items.** Each card is a vertical slice someone can observe,
   checked against Independent, Valuable and Testable. A chain where only the last card
   is observable is horizontal decomposition; cards are not split by layer or built
   infrastructure-first. Preferred splits: workflow step, operation, rule variation,
   data variation, simple then complex, deferred performance; spikes only for real
   unknowns. Infrastructure that enables value is a labeled **enabler** with a "so that"
   and testable criteria.
4. **Write it down.** Gherkin (`Scenario`, `Given/When/Then`, `Scenario Outline`) for
   observable behavior; checklists for refactors and upgrades; unassertable qualities
   become manual verification steps. With an `Acceptance command`, measurable visual
   qualities are Gherkin `Then`s and judgment ones are `Visual: <statement> @ <viewport>`
   items under Verification. Cards stay terse: tables over prose, no narration,
   provenance or status words, each fact stated once. Hands the Tech Lead the decisions
   taken and left open.

## 3 Tech Lead (`/devflow:tech-lead`)

Owns how. Applies `CLAUDE.md`, the skills in the project's `Standards` setting, existing ADRs and domain practice.
Drafts left by a thread without board access are filed later with `/devflow:publish`.

- **Scope check first.** Challenges size against cost; designs for the next increment,
  keeping deferred options open with a cheap seam rather than machinery; splits items
  larger than one PR; routes cuts back to the BA with the cost stated.
- **Slicing by footprint.** Slice boundaries follow files and modules so slices of one
  feature have disjoint footprints. Disjoint cards run as parallel runs; cards that share
  a file run in sequence, the later one listing the earlier as a dependency. A file every
  slice needs (registry, prelude, manifest) goes in the first slice or its own. A file on the
  project's [`Shared wiring files`](project-contract.md) list does not count as shared, unless
  two cards change the same function or declaration in it or one needs the other's change.
- **Tech spec** per card:

  | Section | Content |
  |---|---|
  | Design | Modules and public interfaces touched, data flow, why this approach |
  | Changes | Existing symbols the card reshapes, removes, changes or keeps, or `none` |
  | ADRs | One line per Decision rule of each ADR that applies, or `none` |
  | Footprint | Files and modules the implementation edits, tests included, one line each. Where the test map splits into groups with non-overlapping footprints, the groups are **parts** (`A`, `B`, …) and each test-map entry is tagged with its part. Overlap in one file means one part |
  | Out of scope | Concrete tempting changes the implementer must not make |
  | Test map | Each scenario → (example name: `module::tests::scenario_expected_result`), plus implied edge cases |
  | Gate class | `domain` (rules in the project's domain-logic paths; test review applies) or `glue` |
  | Test plan | Only when the project sets an `Acceptance command` (see [3.3](#33-test-plans)) |
  | One-way doors | What is costly to reverse (persisted format, public API across packages, event shape, new dependency), or "none". A missing one is a review blocker |
  | Risks | Blast radius, performance, migration or save-format concerns |

- **Verification before approval.** Load-bearing claims (trait bounds, API existence,
  `Send`/`Sync`, that kept code still has callers, what a gate script actually reads)
  are checked against source, not assumed. The report carries a **Checked** list; it
  stays out of the card, where file references would rot.
- **ADRs** record decisions that constrain future work: decision and consequences, not
  deliberation.

### 3.1 Spec check

[`scripts/spec-check`](../plugins/devflow/scripts/spec-check) fails a card that leaves a
question unasked; its header is the format reference. It makes no model call.

```mermaid
flowchart LR
    C[Card body] --> S{spec-check}
    S -->|"a caller outside Footprint,<br/>an ADR rule with no line"| F[Fix the spec]
    F --> C
    S -->|pass| P[card publish]
    A["ADR **Applies to:** globs"] --> S
    P --> I[Orchestrate intake:<br/>both critics get the matched rules]
```

| Where | Holds a failure |
|---|---|
| Tech Lead, before approval (new cards and issues edited in place) | By the skill |
| `card publish` (Tech Lead, `refine`, `publish`) | Files nothing |
| Orchestrate intake | Never: it only lists the rules, so filed cards without the sections still run |

It cannot tell whether an answer is true, or find an ADR whose globs are too narrow
([D0119](../docs/decisions/0119-spec-check-before-the-build.md)).

### 3.2 Hand-off to the queue

1. Create the work branch from the base branch and commit the spec there.
2. Publish the card with [`scripts/card publish`](board.md#pluginsdevflowscriptscard): it files the issue,
   links it as a sub-issue of the feature and, with a board, sets `Status=Ready`,
   `Gate class` and `Agent-eligible`. Without a board, the card's status line and labels
   are the record.
3. Link each card it depends on as a blocker, then apply [promotion](#6-promotion).
4. Report the issue number and branch. Next step: `/devflow:orchestrate`.

### 3.3 Test plans

A project that sets an `Acceptance command` plans its acceptance tests before the build,
at two levels.

| Plan | Written | Holds |
|---|---|---|
| Feature test plan | In the feature issue, when the feature is sliced | User journeys that cross cards, personas and roles, seed data per journey, test doubles for third-party services, the suite's seed test (shared setup) |
| Card test plan | In the card's tech spec | Each test-map entry tagged `unit`, `api` or `e2e`, the seed data each scenario needs, the card's `Visual:` items |

Each criterion goes to the cheapest layer that proves it:

| Criterion | Layer |
|---|---|
| Rule or calculation, and a `Scenario Outline`'s examples | `unit` or `api` |
| User journey through the UI | One `e2e` test, one representative example |
| Measurable visual (visibility at a viewport, overlap, placement, contrast) | `e2e` assertion |
| Judgment visual (matches the mockup) | `Visual:` item under Verification |
| Feel or taste | Manual step |

The feature's last card is its journey card: the feature test plan's journeys as `e2e`
tests, depending on every other card, so the seams between cards are tested and
reviewed like any card.

End-to-end tests are slow, flake first and sit outside mutation testing, so they prove
the wiring and leave the rules to cheaper tests. Their conventions are in
`engineering-standards` (Acceptance tests).

## 4 Published issues

The issue is the accepted spec; local files are drafts until published and working
copies afterward.

- The body is the whole spec, readable alone: no header lines, no template comments,
  no repository paths. Other work is referenced as `#N` with its ID and a few words.
- Editing a filed spec means editing the issue body in the same step as the card. From
  `Ready` on, also comment what changed and why.

## 5 Headless refinement (`/devflow:refine`)

One approved `feature` issue in, published card issues out, with no conversation. Reads
the BA and Tech Lead skills and applies their rules, escalating where they would ask.

- **Writes only issues.** No branches, files, ADRs or PRs; never touches the board.
- **Decomposes the uncovered.** Slice boundaries follow files and modules, so cards have
  disjoint footprints where the behavior allows; cards that must share a file are ordered by dependency (listed shared wiring files excepted, as for the Tech Lead). Existing sub-issues are treated as done or in flight
  and are never edited; only uncovered exit criteria are cut. More than eight new cards
  means the feature is too big: it comments a proposed split and stops.
- **Escalates instead of guessing.** Unanswered direction-setting questions, criteria
  that conflict with an ADR, or untestable criteria pause the run: one comment (questions,
  proposed defaults, costs), the `agent-paused` label, a stop. A comment starting with `Resume` resumes it.
  Independent cards may still publish.
- **Publishes** each card with `scripts/card publish` as `[<ID>] <title>`, labeled with the
  feature's line and linked as a sub-issue, then adds them to the feature's item table.
- **Labels** follow `Card review`: `required` applies no label (the user approves by
  applying `agent-ready`); `not required` promotes cards that pass the Tech Lead's
  promotion checks (see [Promotion](#6-promotion)); `domain` promotes only those that count as glue.
- **Reports** once on the feature: cards created, which can run in parallel (disjoint footprints) and which wait on another, deferrals, open questions, labels, and
  a **Checked** section.

## 6 Promotion

`agent-ready` starts an unattended run, so the Tech Lead, `refine` and `publish` apply it only under `Card review: not required` (or `domain`, for a card that counts as glue: gate class `glue` and no Footprint path matching a `Domain-logic paths` glob) and only when every check passes. A project that declares a `Queue label` gets that label instead, and its queue workflow starts each card once its blockers close:

- Gherkin acceptance criteria cover the exit criteria the card serves.
- The tech spec has a test map; the gate class is `glue`, or `domain` with `Domain-test review` `agent` or `not required`.
- The file footprint is listed and does not collide with an unmerged card unless they are ordered (listed shared wiring files excepted).
- No open question or unpublished dependency remains, and no unmerged one unless the label is the project's `Queue label`.
- The card is not human-driven (`Agent-eligible=No`).

A card that fails stays unlabeled and the report names the failed check. Under `required`, skills only report "ready to promote"; the user applies the label.

## 7 Trigger convention

`agent-ready` is the single label that starts unattended work; a runner routes a
`feature` issue to `refine` and anything else to `orchestrate`. The runner is the
consumer's (for example a GitHub Actions workflow); devflow defines only the skills.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| `Card review: domain` lets glue cards skip approval | [D0092](../docs/decisions/0092-card-review-domain-lets-glue-cards-skip-approval.md) |
| Card PRs keep their own review | [D0045](../docs/decisions/0045-card-prs-keep-their-own-review.md) |
| Only a person sets `kind=refactor` | [D0091](../docs/decisions/0091-refactor-items-swap-the-tdd-steps-for-a-behavior-guard.md) |
| Queued cards over issue dependencies | [D0027](../docs/decisions/0027-chains-are-queued-dependencies.md), [D0030](../docs/decisions/0030-chain-stops-at-human-driven-cards.md) |
