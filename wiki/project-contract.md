# Project contract

devflow reads its project-specific settings from the consuming repository's `CLAUDE.md`
and the planning standards it names. Unset optional items disable the step that needs them.

| Setting | Required | Used by | Example |
|---|---|---|---|
| Gate command | yes | orchestrate, ship, agents | `just check` |
| Mutation command | yes | orchestrate step 6 | `just mutants` |
| `Stop gate` | no | the plugin's `gate-hook` Stop hook | `on`: before a session may finish with changed source, the hook runs the `Gate command` and blocks on red, once (a second stop goes through). Unset or `off`: inert. `/devflow:setup` writes `on` |
| Base branch | yes | branches, PRs, diffs | `dev` |
| Planning index and standards | yes | BA, Tech Lead, refine | where features and cards live; ID format; templates; statuses |
| Domain-logic paths | yes | gate class, `pr-review` tier | crates holding game rules; matching items are `domain`, the rest `glue`. `scripts/pr-facts` reads the backticked globs of the nested list under the line naming the setting (`**` and `*` match across directories) |
| Full-platform CI command | no | orchestrate step 9 | `gh workflow run CI --ref <branch>` |
| Docs directory | no | `wiki`, `reviewer` | `wiki/`; without it the docs step is skipped |
| Wiki shared pages | no | `wiki` | backticked paths of pages that many work items change, as a line or a nested list; `wiki` writes a proposal file `<docs directory>/_proposals/<ID>.md` for them instead of editing, so two PRs never conflict on the page, and `/devflow:wiki fold` (run on a schedule by the project) folds the proposals in and deletes them. Unset: every page is edited in the PR (decision D0055) |
| Generate command | no | orchestrate, agents | `just assets`: rebuilds every committed generated file (assets, fixtures, generated code) from its generator. Agents rebuild generated files only through it; unset, a change that needs one rebuilt pauses. The gate should fail while a committed generated file is stale |
| Environment setup command | no | orchestrate, ship | `bash scripts/cloud-tools.sh`; run only when `CLAUDE_CODE_REMOTE=true` |
| `Tracker` | no | every skill and agent that touches work items or PRs | `github` (default) or `azure-devops`; selects the column of the [operations table](#operations) |
| Azure DevOps organization, project and repository | with `Tracker: azure-devops` | every Azure DevOps operation | the `<p>` and `<r>` route parameters and `--org`/`--project` (or `az devops configure` defaults) |
| Work item types | with `Tracker: azure-devops` | tech-lead, refine, publish, *Create child work item* | card type (for example `User Story` or `Product Backlog Item`, per the process) and feature type (`Feature`) |
| Area path, Iteration path | no | *Create child work item* | the team's area and current iteration; unset uses the project defaults |
| `State map` | with `Tracker: azure-devops` | *Claim*, *Set state*, sitrep | the process's State for each devflow status, for example `Ready=New, In progress=Active, In review=Resolved`; later states (testing, closed) belong to people and CI |
| Project board | no | board script, orchestrate, tech-lead | owner and project number; none declared = no board, and every board step is skipped |
| `Board header` | no | tech-lead, refine, publish | `yes`: the project's automation applies a `<!-- board: gate=<class>; eligible=<yes\|no>; priority=<P?> -->` comment at the top of an issue body to the board (`priority` optional). Skills write it and, when the board is unreachable, still file the issue; unset = no header, board fields are set with `scripts/board` |
| `ADRs` | no | `spec-check`, tech-lead, refine, orchestrate intake | `- **ADRs:** \`_todo/adr/\``: the directory of numbered decision records. `scripts/spec-check` matches each record's `**Applies to:**` globs against a card's Footprint; unset, no ADR applies |
| `Card review` | no | BA, Tech Lead, refine, publish | `required` (default), `domain` or `not required`: `not required` lets skills apply `agent-ready` to cards that pass the [promotion checks](planning.md#6-promotion); `domain` does so only for cards that count as glue (gate class `glue`, no Footprint path matching a `Domain-logic paths` glob) |
| `Shared wiring files` | no | tech-lead, refine | backticked exact paths of existing files that many work items edit in separate places (a directory, glob or missing file is not one). Cards whose footprints meet only in these get no dependency for it, unless they change the same function or declaration there. A project's queue workflow may read the same line, so keep the paths on it. Unset or `none`: every shared file orders cards |
| `Queue label` | no | Tech Lead, refine, publish | A label name (moho: `agent-queued`). When set, promotion applies it instead of `agent-ready`, and the project's queue workflow starts each queued card once every item blocking it is closed |
| `Domain-test review` | no | orchestrate, pr-review | `required` (default), `agent` or `not required` |
| `Acceptance command` | no | BA, Tech Lead, refine, orchestrate, test-writer | `npx playwright test`: runs the committed end-to-end suite against the started app. Set means the project uses acceptance tests: features get a feature test plan, cards a test plan with layer-tagged test-map entries and `Visual:` items ([Planning](planning.md#33-test-plans)); unset means none of these. Orchestrate runs it after the gate on items with `e2e` entries |
| `Acceptance test paths` | with `Acceptance command` | orchestrate, implementer, test-writer | globs, in the same format as the domain-logic paths, covering the acceptance suite and its runner config (`e2e/**`, `playwright.config.ts`); `scripts/e2e-guard` rejects implementer changes to them |
| `App start command` | with `Acceptance command` | orchestrate, test-writer | `just serve-test`: a script, never inferred, that starts the app with freshly seeded data and returns once its health check passes; non-interactive, no external secrets, third-party services stubbed |
| `App URL` | with `Acceptance review` | orchestrate, acceptance-reviewer | `http://localhost:5173`: where the started app answers |
| `Acceptance review` | no | orchestrate | `off` (default) or `agent`: orchestrate step 10 runs `devflow:acceptance-reviewer` against the running app on items with `e2e` entries or `Visual:` items. Needs `Acceptance command` |
| `App stop command` | with `Acceptance command` | orchestrate, test-writer | `just serve-test-stop`; runs even after a failed acceptance run |
| `PR approval` | no | pr-review | `off` (default) or `agent`: `agent` lets a verdict of `approve` with `Sign-off: agent` be submitted as a forge approval; `off` posts it as a comment. A `reject` requests changes under either value |
| `PR follow-ups` | no | pr-review | `comment` (default): follow-ups are listed in the review; `issue`: also filed (at most 3 per review, label `follow-up`, never `agent-ready`); `off`: omitted |
| `Human-only paths` | no | pr-review | globs, in the same format as the domain-logic paths, whose changes always set `Sign-off: human`, on top of the built-in triggers |
| `Security paths` | no | pr-review | globs, in the same format as the domain-logic paths, that `scripts/pr-facts` lists as `security_hits` on top of its built-in CI, infrastructure, auth-by-name and risky-construct rules; any hit runs `security-critic`, on either tier; `**` runs it on every review |
| `CI covers` | no | pr-review | the commands CI already runs on every PR head, each with the backticked regex of its CI check name: ``gate (`^Gate`), mutation (`^Mutants`)``. When every matching check concluded success on the head, `scripts/pr-facts` reports `ci_covers.<command>.state: passed` and the defect finder does not rerun that command. The check must fail whenever the command would (a gate failure, a surviving mutant); a command with no regex, or no matching check, is rerun. GitHub only: `pr-facts` reads check runs through `gh` |
| `Advisory reviewers` | no | pr-review, respond | backticked logins of reviewers whose comments are advisory, such as an automatic Copilot review (`copilot-pull-request-reviewer[bot]`, `Copilot`). `scripts/pr-facts` lists their top-level inline comments since the last review; `pr-review` sends each (at most 5) to the refuter as an unclassified finding and counts them on its `Advisory` line; `respond` never acts on their threads. Branch rules must not require their threads resolved for agent-merged PRs |
| `Append-only paths` | no | pr-review | globs of gate lists that only grow stricter (a file naming the sources a gate checks); a change that deletes no line is not a gate-configuration Sign-off trigger. Any deleted line is. |
| `Sharded review` | no | pr-review | `on` or `off` (default `off`). `on`: a diff past 400 source lines and up to 3000 is reviewed in shards of at most 400 lines plus an integration pass, with no size trigger; a larger diff, or a deleted file over 400 lines, still sets `Sign-off: human` (D0094). `DEVFLOW_SHARDED_REVIEW` overrides it in evals. |
| `Standards` | no | orchestrate, respond, pr-review, tech-lead, refine, BA, sitrep | ordered devflow skill names, e.g. `engineering-standards, dotnet-standards, azure-standards`; each resolves to `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md` (devflow skills only), and workers receive only the paths in their brief; unset = `engineering-standards` |
| Pre-commit change check | no | ship, agents | a project-defined command, e.g. a script listing changed public symbols |
| `PR_REVIEW_MAX_ROUNDS` (repository variable, not `CLAUDE.md`) | no | pr-review | fix rounds before a reject routes to a person; default 3 |

Review-point semantics are in [Overview](overview.md#human-review-points).

### Gate add-ons

Two plugin scripts turn prose rules into checks
([D0064](../docs/decisions/0064-path-settings-and-comment-references-are-checked.md)). Each
runs from the repository root, needs bash, git, grep and awk, and exits non-zero on a
failure, so a project can append it to its `Gate command` or run it as a CI step:

| Script | Fails when | devflow runs it |
|---|---|---|
| `${CLAUDE_PLUGIN_ROOT}/scripts/path-check` | a `Domain-logic paths`, `Human-only paths` or `Security paths` glob matches no tracked file, so a rename would silently drop code from the full review tier, human sign-off or the security read | orchestrate, before ship (step 12) |
| `${CLAUDE_PLUGIN_ROOT}/scripts/comment-refs [--base <ref>]` | a comment line in a C-family source added since the merge base names an issue or PR (`#123`, `GH-123`, `PR 12`) or a planning ID (`ENG-F2-03`, `F2-03`) | comment-audit, first |

CI running `comment-refs` needs the base branch fetched with full history
(`fetch-depth: 0`). Headless runs need both scripts on the `--allowedTools` list.

## Operations

The operations skills perform on work items and PRs (read work item, edit body, comment on
work item, add label, create child work item, list children, set state, open PR, read PR, read review threads, reply
to thread, read PR review context, submit review, resolve review thread, label PR, find open
issues, file follow-up) are defined once, per tracker, in
[`plugins/devflow/operations.md`](../plugins/devflow/operations.md). Skills name the
operation; the `Tracker` column supplies the command. `scripts/board` and `scripts/card`
stay GitHub-only. A project that declares no board skips every board step. `Tracker` is `github` or `azure-devops`; the Azure DevOps column is Unverified.

## Planning standards the plugin assumes

- Features are planned before cards; cards have stable IDs of the form
  `<LINE>-F<n>-<NN>`. Milestones are `<LINE>-M<n>` and document sections follow the
  numbering rules in `engineering-standards`.
- A card has acceptance criteria and a tech spec (design, out of scope, test map, gate
  class, risks). Issue titles are `[<ID>] <title>`.
- A published issue's body is the complete spec. Finished items' local files are
  removed per the standards.
- Feature integration branches, where the project uses them, are declared in
  `CLAUDE.md`; card PRs into such a branch do not auto-close issues.

## Labels

| Label | Meaning |
|---|---|
| `feature` | Parent issue; `refine` accepts only this |
| `agent-paused` | A run is waiting for a person; a comment starting with `Resume` restarts it |
| `agent-ready` | Starts an unattended run (routed by issue type); with `Card review: required`, or `domain` for a domain card, applied by the user to approve a card |
| `Queue label` value | Approved and waiting for its blockers; the project's queue workflow replaces it with `agent-ready` when none is open. Only a project with a queue workflow sets it |
| line label (for example `strategy`) | Copied from the feature onto its cards |
| `follow-up` | Filed by `pr-review` from a confirmed non-blocking finding; a backlog observation, never `agent-ready` |
| `needs-human` | Set by `pr-review` on a PR whose reject is routed to a person |
| `review:full` | On a PR, forces the full review tier |

## Commits

devflow skills commit and push as their procedures say (tests, implementation, refactor
and docs as separate commits); invoking the skill is the request. A personal or project
rule against unprompted commits needs an exception for `/devflow:*` skills, or the run
stops at its first commit.

## Cloud environments

Cloud threads do not load plugins from a repository's `.claude/settings.json`. The
plugin must be provided through the environment's own plugin settings or a linked
checkout of this repository, kept current with `main`.
Threads that only edit text skip the environment setup command.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| Path settings checked by scripts | [D0064](../docs/decisions/0064-path-settings-and-comment-references-are-checked.md) |
| Review points and promotion | [D0092](../docs/decisions/0092-card-review-domain-lets-glue-cards-skip-approval.md) |
| Shared wiring files | [D0124](../docs/decisions/0124-shared-wiring-files-do-not-hold-a-queued-card.md), [D0125](../docs/decisions/0125-planning-does-not-order-cards-on-shared-wiring-files.md) |
| Append-only and lock-only changes | [D0093](../docs/decisions/0093-gate-list-additions-and-cargo-lock-only-changes-are-not-sign-off-triggers.md) |
| Sharded review and its limits | [D0094](../docs/decisions/0094-large-diffs-are-reviewed-in-shards-not-signed-off-by-size.md), [D0103](../docs/decisions/0103-a-large-diff-that-changes-a-shared-interface-or-format-needs-a-person.md) |
| Advisory reviewers | [D0025](../docs/decisions/0025-advisory-reviewer-comments-go-to-the-refuter.md) |
| Shared wiki pages | [D0055](../docs/decisions/0055-shared-wiki-pages-change-by-proposal.md) |
