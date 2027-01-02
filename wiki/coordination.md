# Coordination

Rules for running several agents at once without them talking to each other. Each
kind of information has one home, so lanes never need a side channel.

## Lanes

A lane is a long-lived workstream with its own context, such as one per product line or
component (for example engine, strategy game, FPS), plus an optional lane for cheap
work against a written spec. In Claude Code Projects a lane is a project; its threads
hold design discussion, planning and implementation.

| Layer | Holds | Written by |
|---|---|---|
| Lane projects | Design discussion, planning and implementation threads | Humans and the lane's coordinator; decisions leave as cards, ADRs or hand-off blocks |
| Issues | Specs (body), deviations and decisions (comments) | Planning threads file them; any thread edits the body when scope changes and comments on deviations |
| Planning drafts, ADRs, roadmap | Unapproved drafts, decisions, order of work | Planning sessions |
| Wiki | Documentation (source of truth) | Orchestrator through `/devflow:wiki`, planning sessions |
| Project board | State and priority | Automation (Status); humans (Ready, Agent-eligible, priority) |
| Session transcripts | Nothing durable | none |

## Rules

- **One thread per card.** A cloud thread has its own branch and its own copy of the
  repo, so it sees only what is committed. Hand-offs travel through issues and the
  board, not project files. Independent cards may run in parallel; cards that depend on
  each other or share files run in sequence or on a feature integration branch. Files on the
  project's `Shared wiring files` list are the exception ([D0125](../docs/decisions/0125-planning-does-not-order-cards-on-shared-wiring-files.md)).
- **Ordered cards queue.** Order is `blocked by` on the issues. With a `Queue label`, an
  approved card waits under it and the project's queue workflow starts it once every
  blocker closes. Cards merge into the base branch one by one.
- **Shared doc pages change by proposal.** A page listed under `Wiki shared pages` is
  folded from per-item proposal files, so two PRs never conflict on it.
- **Parallelism is bounded by review.** Add threads only while the review queue stays
  short; human review is the bottleneck, not agents.
- **Approval precedes implementation.** Planning threads leave cards as drafts for
  review (unless `Card review` is `not required`, or `domain` and the card is glue); on approval the thread files the
  issue with `gh` and deletes the draft. Where a thread must also set board fields it
  cannot reach, the Tech Lead skill keeps the draft instead ([Board](board.md#unreachable-board)). An implementation thread starts only for a published card.
- **Cross-lane needs go through a request,** not a shared edit. The requesting lane
  files an issue; the owning lane designs the answer. Dependency direction is enforced
  by a layering check in the gate, not by convention.
- **Shared files belong to planning.** Roadmap, planning index, `CLAUDE.md`, workspace
  manifests and layering config are edited only by planning sessions. An implementation
  PR edits code and docs, and records deviations in an issue comment and scope changes
  in the issue body.
- **Broad moves are announced and kept short.** A change spanning many files across
  lanes pauses the affected lanes, lands on a short-lived integration branch, and lanes
  rebase afterwards.
- **Lane context loads by directory.** A short `CLAUDE.md` at a lane's root points at
  its design doc and constraints, so an agent working there picks it up unprompted.
- **After a batch of merges:** `/devflow:sitrep project`, then update lane project
  instructions if a lane's rules changed. Issues and the board are current; drafts a board-less
  thread left behind are filed with `/devflow:publish`.

## Work items agents can implement

Agents implement exactly what the card says, so vague cards produce vague code.

- Name the observable outcome, not the component.
- Give every acceptance scenario an observable or assertable `Then`.
- State what is out of scope.
- Put anything checkable only by hand under Verification.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| Chains are queued dependencies, advanced by script | [D0027](../docs/decisions/0027-chains-are-queued-dependencies.md), [D0028](../docs/decisions/0028-chain-advances-on-events-with-a-cron-backstop.md), [D0029](../docs/decisions/0029-chain-cards-merge-into-dev.md), [D0030](../docs/decisions/0030-chain-stops-at-human-driven-cards.md), [D0057](../docs/decisions/0057-chain-slots-count-active-items-and-start-by-priority.md) |
| No start on an overlapping footprint | [D0054](../docs/decisions/0054-footprint-aware-start.md), [D0124](../docs/decisions/0124-shared-wiring-files-do-not-hold-a-queued-card.md) (shared wiring files excepted) |
| Conflicts resolved only when present | [D0031](../docs/decisions/0031-conflicts-resolved-only-when-present.md), [D0053](../docs/decisions/0053-a-conflict-is-not-a-review-blocker.md) |
| No feature integration branches by default | [D0052](../docs/decisions/0052-feature-branches-do-not-fix-merge-churn.md) |
| Shared wiki pages | [D0055](../docs/decisions/0055-shared-wiki-pages-change-by-proposal.md) |
