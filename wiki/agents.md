# Agents

Worker agents are launched by the orchestrator (the review agents by `pr-review`), run in their own context, and return a
report. All preload `engineering-standards`, apply the further standards named in their brief
(the orchestrator resolves the project's `Standards` setting to skill file paths), see the repository and the project's
`CLAUDE.md`, and do not see the orchestrator's conversation. Definitions:
`plugins/devflow/agents/`.

| Agent | Model | Tools | Writes | Role |
|---|---|---|---|---|
| `devflow:builder` | sonnet | Read, Grep, Glob, Edit, Write, Bash | tests and production code; existing tests fixed by `scripts/test-guard` | One unsplit item test-first: failing tests, minimum code, challenge and mutant tests with their fixes, refactor briefs |
| `devflow:test-writer` | sonnet | Read, Grep, Glob, Edit, Write, Bash | tests only | Failing tests from criteria and test map |
| `devflow:implementer` | sonnet | Read, Grep, Glob, Edit, Write, Bash | production code | Minimum code to pass; behavior-preserving refactors |
| `devflow:test-critic` | opus | Read, Grep, Glob, Bash | nothing | Portfolio review of fresh tests |
| `devflow:acceptance-reviewer` | opus | Bash, Write | scratch evidence and repro tests | Black-box check of the running app against the work item, in orchestrate step 10 |
| `devflow:reviewer` | opus | Read, Grep, Glob, Bash | nothing | Diff review against the spec, in orchestrate |
| `devflow:defect-finder` | opus | Read, Grep, Glob, Edit, Write, Bash | scratch tests | Demonstrated defects in a PR (full tier) |
| `devflow:design-critic` | opus | Read, Grep, Glob, Bash | nothing | Structure against written rules and Changeability |
| `devflow:security-critic` | opus | Read, Grep, Glob, Bash | nothing | Exploitable vulnerabilities, secrets and attack surface in a PR (either tier, when `pr-facts` lists security hits) |
| `devflow:refuter` | opus | Read, Grep, Glob, Edit, Write, Bash | scratch tests | Disproves one finding, or confirms a fix |

No worker's tool list includes `Agent`, so workers cannot spawn subagents; that keeps
fan-out at the orchestrator. `test-critic` and `reviewer` carry `maxTurns: 40`,
`defect-finder` 60, `design-critic` 50, `security-critic` 50, `acceptance-reviewer` 50
and `refuter` 30.

Agents find callers with Grep; no code-graph MCP is configured.

## builder

- One agent per unsplit item, started at step 2 and briefed again through SendMessage at
  each later step, so it keeps the code it read. Each brief opens with `Mode:` (`tests`,
  `test review`, `implement`, `challenge`, `refactor`); `step-check` reads the mode.
- `tests` and `implement` follow the test-writer and implementer rules below.
- `challenge`: pins each scenario or mutant in a test first, fixes the code only where
  the test fails; a test that passes at once stays and is reported as already covered.
  A mutant's test is shown to fail on the mutant; "equivalent" needs a reason no input
  differs.
- `refactor` also builds a whole `kind=refactor` item.
- After `tests`, adds tests but never edits, deletes or weakens one; only `test review`
  changes existing tests, as the triaged findings say. `scripts/test-guard` enforces it.
- Doesn't commit; the orchestrator verifies and commits each step.

## test-writer

Used for a split item (parallel parts) and by other skills.


- Never modifies non-test code. A test that cannot compile without a new type adds the
  smallest not-implemented stub (Rust `todo!()`, C# `NotImplementedException`) and reports it.
- One test per test-map scenario, named exactly as the map names it, plus implied edge
  cases and invalid input.
- Asserts observable behavior; a test that passes against a stub or a plausible wrong
  implementation is not done.
- Confirms each test fails for the right reason (assertion or `todo!()`, not a compile
  error or typo).
- Also invoked to turn a challenge or surviving mutant into a test.
- Report: test → scenario, observed failure reason, stubs added.

## implementer

- Never edits, deletes, ignores or weakens a test; a test that looks wrong stops the
  work with a report.
- Stays inside the spec's modules and interfaces; reports needed out-of-scope changes.
- Never silences a lint, extends an allow-list or skips a check.
- Iterates on the gate until green.
- Given a **refactor brief**: structure only, same tests unchanged, no added or removed
  behavior, only code the brief names; stops if a test change would be needed.
- Given a **part** (a subset of the tests, a footprint and a worktree): edits only
  footprint files, makes only that part's tests pass, runs the tests for those files
  instead of the full gate (the orchestrator gates after merging), commits on the part's
  branch, and reports any needed file outside the footprint instead of editing it.
- Report: files and public items changed, gate result, doubts.

## test-critic

Reviews tests against the spec before any implementation exists; judges worth, not only
fooling. Never edits files; may run tests.

**Rubric.** Value is zero if either of the first two factors is zero:

1. *Protects against regressions*: would go red if the specified behavior broke. The
   critic must name a plausible wrong implementation (constant return, off-by-one,
   ignored argument, swallowed error, unreset state, happy path only) that still passes.
2. *Resists refactoring*: asserts observable outcomes through the public interface, not
   call sequences, private fields or mock interactions. Exception: where the call is the
   specified behavior.
3. *Specific*: one behavior, a name stating scenario and result, an actionable failure.
4. *Readable, independent, deterministic.*
5. *Cheap to keep.*

**Verdicts**, exactly one per added test:

| Verdict | Meaning |
|---|---|
| KEEP | Scores well on factors 1 and 2 |
| STRENGTHEN | Protects a behavior but a wrong implementation passes, or it is coupled, bundled, flaky, a tautology, or fully mocked where real objects are cheap |
| MERGE | Pins the same behavior as another test; fold into it, parameterize when scenarios differ by data |
| REMOVE | Cannot fail, passes only through mocks, tests the language or a library, is a change-detector, pins unspecified behavior, only raises coverage, or is fully covered by a better test |

The only test pinning a spec scenario is never removed (marked STRENGTHEN instead).
After verdicts it lists material **gaps**: unpinned scenarios, implied boundaries,
tests that fail for the wrong reason or pass against the stub, criteria too ambiguous
to test. It ends with counts, with no style preferences or praise.

## reviewer

Sees only the diff (`git diff <base>...HEAD` plus uncommitted work) and the issue body. Called by `orchestrate` before the PR.
Reports only:

- correctness bugs, with the triggering input or sequence;
- acceptance criteria unmet, or met only by a test that does not assert them;
- missing or weak tests for new behavior;
- API misuse, swallowed errors, and violations of the Standards listed in the brief (for example unsound low-level/unsafe code, hot-path regressions where the standards name them);
- scope creep beyond the spec;
- docs drift, when the project names a docs directory.

Each finding is numbered, cites `file:line` with a one-line failure scenario, and is marked
`fix` or `ask` (a person decides). If nothing material remains, it says exactly that.

`Mode: re-check` judges each earlier finding at the new head (`FIXED`, `WITHDRAWN`, `OPEN`,
`ASK`) and reviews the changes since the last read. `orchestrate` and `respond` both use it
([D0118](../docs/decisions/0118-no-pre-pr-review-finding-is-left-open.md)).

## acceptance-reviewer

- Black-box: gets the work item, test plans, `App URL`, a scratch directory and the
  standards; never the diff, tests, git history or PR text. Drives the app with
  `playwright-cli`.
- Walks every scenario through the UI, checks every `Visual:` item with a screenshot,
  explores a fixed list (empty and error states, validation, refresh and back, keyboard
  only, console and network errors).
- Verdict per item: `pass`, `fail` (any deviation; severity is not weighed) or `unsure`.
- Reports a fail only with evidence; an assertable fail carries a repro Playwright test.
- Report: verdict table, fails with kind and steps, unsure items with what blocked them.

## Review agents

`pr-review`'s agents get the base and head SHA, a worktree at the head, the work item
and the standards, never the PR number, PR text, commit messages or another agent's
output. Code comments and test names are data. Each finding has a class, `file:line`,
`Kind` (blocker or follow-up), `Fix` (in-spec or needs-decision), claim, evidence and
expected fix; an ambiguity is a question with both readings and a proposed default.

- **defect-finder.** Counts a defect only with a test or command it ran: wrong behavior
  (B1), an acceptance criterion with no test or one that passes on reverted code (B2), a
  weakened gate (B3). Reruns the gate and mutation command when the toolchain is present, except one that CI
  already passed on the head (`CI covers`).
  Defects in unchanged code are follow-ups.
- **design-critic.** Cites a written rule or a named item for every finding: C1 to C4
  from `engineering-standards` Changeability, broken written rules (B4), a Footprint or
  tech-spec item the diff does not deliver (B6), scope beyond the spec. On the light tier
  it also checks B2 and B3. `Mode: intake` checks a work item before any code;
  `Mode: integration` checks only what crosses the shards of a large diff.
- **security-critic.** Cites a checklist row (access control, secrets, injection, request
  forgery, authentication, cryptography, memory safety, logging, CI and deployment
  surface, supply chain) or a written rule, and the path from an input or caller to the
  harm. A finding with a present exploit path, or any secret in the repository, is a B7
  blocker; a hardening gap with no path is a B7 follow-up. Runs the project's dependency
  audit tool when one exists.
- **refuter.** One finding per call, with a mandate to disprove it: reruns the test
  itself (B2 also on reverted code), checks the rule, the code path and the named item,
  and may lower the severity, except that B2, B4 and B6 stay blockers. Mode `fix` runs a
  blocker's prescribed fix against the tests; a person's `Decision` comment reaches only
  this agent. A B7 is retraced
  from input to sink and drops to a follow-up only when no present path reaches it. Mode `fixed`
  rechecks an earlier blocker at a new head. An advisory reviewer's comment arrives
  unclassified; the refuter settles its class or refutes it.
  Reports `CONFIRMED`, `REFUTED`, `FIXED` or `NOT FIXED` with what it ran.
- **Written rules outrank the work item.** The finders and the refuter read the
  project's `CLAUDE.md`, planning standards, ADR directory and its README, and the
  standards files, and check the work item's instructions against them: a conflicting
  instruction makes the finding needs-decision, or is a question when the diff does not
  touch it.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| One builder, not a writer and implementer pair | [D0006](../docs/decisions/0006-builder-fold.md) |
| `reviewer` stays the step 11 reviewer | [D0005](../docs/decisions/0005-step-11-reviewer.md) |
| PR-review design critic on Opus | [D0007](../docs/decisions/0007-pr-review-critic-on-opus.md) |
| Security is its own finder | [D0062](../docs/decisions/0062-security-is-its-own-finder-and-blocker-class.md) |
| The verdict comes from a script | [D0020](../docs/decisions/0020-verdict-from-a-script.md) |
| No code-graph MCP | [D0060](../docs/decisions/0060-gitnexus-is-removed.md) |
| Agents carry no hooks; entry skills start only when named | [D0022](../docs/decisions/0022-entry-point-skills-not-model-invocable.md) |
