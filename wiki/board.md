# Board

This page covers the GitHub Project board. With `Tracker: azure-devops` no board is declared: Status is the work item's `System.State` ([operations](../plugins/devflow/operations.md)).

A GitHub Project (v2) board is optional. When the project's `CLAUDE.md` names one, its
**Status** field is the record of item state and replaces card status and the
`agent-ready` label as the pickup mechanism.

## Fields

Single-select fields; names must match exactly.

| Field | Options | Set by |
|---|---|---|
| Status | Backlog, Needs spec, Ready, In progress, In review, Done | Tech Lead (`Ready`), orchestrator (`In progress`, `In review`), project automation |
| Priority | P0, P1, … (sorted by name; lower is more urgent) | human |
| Gate class | `domain`, `glue` | Tech Lead |
| Agent-eligible | Yes, No | Tech Lead on request; `No` when the user drives the item personally |

## Queue

The orchestrator's queue is open issues with Status `Ready`, Agent-eligible `Yes` and no
open blocking issues, ordered by Priority (missing sorts last). It claims an item by
moving it to `In progress`; an item already `In progress` belongs to another session.

## `plugins/devflow/scripts/board`

Resolves field and option names to the API's opaque IDs so skills never handle them.
Requires `gh` with the `project` scope (`gh auth refresh -s project`).

| Command | Effect |
|---|---|
| `board set <owner> <number> <issue-url> Field=Option …` | Sets fields; adds the issue to the board if absent |
| `board get <owner> <number> <issue-url>` | Read-only; reads at most 1000 items |
| `board next <owner> <number>` | Prints the URL of the queue head |
| `board probe <owner> <number>` | Read-only reachability check |

Exit codes: `1` error, `3` empty queue (`next`), `4` issue not on the board (`get`),
`5` board unreachable (any subcommand). Owners may be users or organizations. With
`GITHUB_ACTIONS=true`, `set` and `probe` exit `0` without output: Board sync owns Status
in Actions runs.

## `plugins/devflow/scripts/card`

```
card link <issue-number> <blocker-number>
card publish <feature-issue-number> <title> <body-file> [--label <name>]... [--board <owner> <number> <Field>=<Option>...]
```

`publish` first runs [`spec-check`](planning.md#31-spec-check) on the body and files
nothing when it fails.

`link` marks an issue as blocked by another, which `board next` and a queue workflow
honor. `publish` creates the issue, links it as a sub-issue of the feature, optionally sets board fields,
and prints `#<n> <url>`. Exit `5` means the board part was unreachable: the issue is
still filed and linked, and only its board fields are missing.

## Board header

With `Board header: yes` in the project's `CLAUDE.md`, an issue body may start with `<!-- board: gate=domain; eligible=yes; priority=P2 -->`. The project's automation (for moho, the Board sync `Fields` job) applies Gate class, Agent-eligible and Priority from it when the issue is opened or its body edited, and sets Status to Backlog if the item has none. Values match option names ignoring case; unknown keys or values fail the run. This lets a cloud thread, which cannot use GraphQL, file a fully described card; the automation spends 2 to 3 requests per card against one token instead of a per-field script.

The header's automation may also advance Status: moho's moves a card to Ready once its
body has a tech spec and its header a gate class.

## Unreachable board

Some environments (cloud threads, runners with a default app token) cannot use GraphQL
or Projects. Skills detect it by `board` exit 5 (`board probe` checks before the first
publish). When it happens:

- The orchestrator skips every board read and write. Where an Action moves Status on PR
  and label events, nothing is lost and the run does not mention it, in the PR body or its
  final report, and never asks a person to set the board; the PR body lists only a Status
  change no event covers.
- With `Board header: yes` the Tech Lead files the issue with the header and the automation sets the fields. Otherwise it does not file an issue, since one without Status, Gate class and
  Agent-eligible is half-published. The card stays a local draft (`Status: Draft`,
  intended gate class and labels, full spec) for a full-access session to file with `/devflow:publish`.
- `refine` is unaffected: it never touches the board.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| Chain slots and start order | [D0030](../docs/decisions/0030-chain-stops-at-human-driven-cards.md), [D0057](../docs/decisions/0057-chain-slots-count-active-items-and-start-by-priority.md) |
| The queue and its advancer | [D0027](../docs/decisions/0027-chains-are-queued-dependencies.md), [D0028](../docs/decisions/0028-chain-advances-on-events-with-a-cron-backstop.md) |
