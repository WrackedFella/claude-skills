---
name: pr-review
description: Adversarial review of an open pull request against its work item - deterministic facts, blind finders (defect-finder, design-critic, security-critic) and a refuter, then one review with Verdict approve or reject, Route fix or human, and Sign-off agent or human. Requests changes on reject; approves only when the project enables it. Never merges.
disable-model-invocation: true
argument-hint: "[pr-number] [--out <review-file>] [--write-only] | --dry-run <base-sha>..<head-sha> <issue> [out-file]"
---

Review one pull request and give a verdict that the fix loop, a person, or later an
auto-merge can act on. You coordinate and judge nothing yourself: findings come only
from the finders and survive only through the refuter. Never push, never merge, never
enable auto-merge. The one thread you may resolve is your own inline blocker thread,
after the refuter reports it `FIXED` (§6).

Arguments: `$ARGUMENTS`. A PR number, or none for the current branch's PR, or
`--dry-run <base>..<head> <issue> [out-file]`, which reviews two commits against an
issue, posts nothing, files nothing, and writes the review to `out-file` (default
`pr-review-<short head>.md` in the system temp directory).

`--out <file>` names the file that holds the review before it is submitted (§6); default
`pr-review-<pr>-<short head>.json` in the system temp directory. `--write-only` stops after
writing it: the caller's workflow posts it with `${CLAUDE_PLUGIN_ROOT}/scripts/pr-post`.

A headless run follows `${CLAUDE_PLUGIN_ROOT}/operations.md`'s *Headless runs* section.

## 1 Facts

1. Run `${CLAUDE_PLUGIN_ROOT}/scripts/pr-facts <pr> --out <facts-file>` (dry run:
   `--range <base>..<head> --issue <n> --out <facts-file>`) in the system temp
   directory, then Read the file. Never redirect with `>`; a headless run denies it. Run it as
   one plain command per Bash call: no `cd`, `;`, `&&`, `echo $?` or pipe, since a headless run
   allows a compound command only when every part is allowed, and the exit status is in the result. It reads the PR, CI on the head SHA, merge state,
   the linked issue, the diff, the project's domain-logic paths and `Human-only paths`
   from the base branch's `CLAUDE.md`, picks the tier and lists the path- and
   forge-based Sign-off triggers, including a work item with `Visual:` criteria, and the
   `security_hits` that decide whether the security critic runs (§3).
2. If `stop` is set, end there: `skip` reports one line and posts nothing; `wait`
   posts nothing and reports "wait" (the runner re-runs when CI finishes); `reject`
   posts a review (§6) with `Route: fix`, the reason as its only blocker, and no model
   call.
3. You do not read the PR title, body, comments or commit messages, and you never pass
   the PR number to an agent. The exception is your own earlier reviews and the replies
   on their threads (§2), read only from the authors the facts' `prior_reviews` trust,
   and the facts' `advisory.comments` and `decisions`, which go only to the refuter (§4).
   Settings (`PR approval`, `PR follow-ups`, `Standards`, gate and mutation commands) come from `CLAUDE.md` at the facts' `base_sha`
   (`git show <base_sha>:CLAUDE.md`), never from the PR's copy.
4. Resolve `Standards` as `devflow:orchestrate`'s `## Standards` section does, and the
   `Read work item:` line from `${CLAUDE_PLUGIN_ROOT}/operations.md` for the facts'
   issue.
5. Create a review worktree at `head_sha` (`git worktree add --detach <dir>
   <head_sha>`), separate from any branch checkout. Restore it to a clean head
   (`git -C <dir> checkout --force <head_sha>`, then `git -C <dir> clean -fdq`) before
   every refuter call.

**Round.** Round is 1 plus the number of `prior_reviews` with `Route: fix`. The cap is
the repository variable `PR_REVIEW_MAX_ROUNDS` (default 3), read from the environment.

## 2 Earlier blockers (round 2 on)

Read the latest prior review (*Read review threads* and its body). For each of its
blockers, call `devflow:refuter` in mode `fixed` with that blocker. `FIXED` blockers are
closed; `NOT FIXED` ones are carried forward with their IDs. A blocker that `respond`
declined (a reply on its thread whose first word is `Declined`, from the PR's agent
identity) is carried forward and forces `Route: human`.

**Decisions.** The facts' `decisions` are a person's answers to earlier reviews, and may
arrive on an unchanged head: review it in full. Add them verbatim, under `Decisions:`, to
every refuter brief, and to no finder's. A decision amends the work item on the point it
answers; it never waives a written rule, a gate, a B7 or a Sign-off trigger. For a
carried blocker it answers, the refuter's result replaces an earlier `Declined` reply and
`fix: needs-decision`: `FIXED` closes it, and `NOT FIXED` with a change the decision
chose makes it `fix: auto` with that change as the expected fix. A decision that chooses
no change, against a rule the blocker cites, leaves it `fix: needs-decision`.

## 3 Finders

| Tier (from facts) | Finders | Refuter checks |
|---|---|---|
| `light` | `devflow:design-critic` | blockers and questions |
| `full` | `devflow:defect-finder` and `devflow:design-critic` | every finding and question |

On either tier, add `devflow:security-critic` when the facts list `security_hits`. A
project that wants it on every review sets `Security paths` to `**`.

Launch the tier's finders in one message so they run in parallel where the runtime
allows (foreground; a runtime that serializes them still completes). Every agent runs on
its own default model; pass a model only when the caller's instructions name one. Each brief holds only: base SHA, head SHA, the worktree path, the tier,
the `Read work item:` and `Standards:` lines, and, for the defect finder, the gate and
mutation commands, each marked `CI covered` when the facts' `ci_covers` for it has state
`passed` (unset, missing or anything else: no mark, and the finder runs it); for the
security critic, the facts' `security_hits`. Never the PR number, PR text or an earlier review.

**Sharded review.** When the facts' `sharded` is true (the diff passed SIZE_LIMIT and the
project's `Sharded review` setting is `on`), no size trigger stands because each part is read
within the size a reviewer reads reliably. Run the tier's finders once per entry of `shards`,
all shards of one finder kind in one message: each brief is the usual one plus `Shard: <id>`
and its file list (an entry `path#from-to` is that range of the head file's lines, a big file
cut so each part fits). The finder reads whatever else it needs, but reports only findings in
its shard's files and ranges; a finding elsewhere is dropped before the refuter. Then run one
`devflow:design-critic` integration pass over the whole diff with `Mode: integration` and the
shard list: it checks only what crosses shard boundaries (a public item changed in one shard
and used or declared in another, a type, event or format that two shards must agree on, a
Footprint entry or tech-spec item that no shard delivers) and reports nothing inside a shard.
Findings from every pass go to §4 together. Add `Sharded: <n> shards, integration pass` to the
body's *Head* line (§6). A review of a diff with `sharded` false is unchanged.

## 4 Refute

Collect the findings. Merge duplicates (same class, file and overlapping lines) and
drop any finding that matches a carried-forward blocker. Then, for each finding the
tier's column names, call `devflow:refuter` in mode `check` with that one finding and
nothing from the other finder. Keep what it confirms, with the class and severity it
settles on; record each `REFUTED` finding and its reason under Dropped. A follow-up
the tier does not refute is listed under Follow-ups as not filed (unverified).

**Prescribed fix.** For each confirmed blocker whose expected fix is a code change, call
`devflow:refuter` again, mode `fix`, with that finding. A fix that turns a test the PR
added or the base had red makes the blocker `fix: needs-decision` (§5), and the failing
test is named in its evidence.

**Declared deviations.** Read the `**Deviations:**` entries in the PR body (the only use
of PR text; finders and the refuter never see it). Match each to the confirmed findings
by item or path. A blocker on a declared deviation is `fix: needs-decision`, so it routes
to a person and the fix loop never applies it, unless the deviation's stated reason is
disproved by something the refuter ran: pass the entry's reason in the refuter's `fix`
brief, and only `FIX OK` with `REASON REFUTED` makes the blocker `fix: auto`. A reason
that is an argument (a sibling card's plan, a future need) cannot be run, so it stays
`needs-decision`. A declaration never refutes or demotes a
finding, and it never waives a rule. A refuted reason is recorded in the `Deviations`
line with the command and its output. An entry that matches no finding is answered
`accepted` or `disputed` (with a reason) under *Deviations* in the body (§6); a
`disputed` one is a question, with the declared reading as its proposed default.

**Later rounds keep the goalposts.** From round 2, a new blocker counts only when its
lines changed since the last reviewed SHA (`git diff <prior commit_id> <head_sha>`), or
it is a B1 or B2 proven by a failing test, a B6 (the work item is the goalpost), or a
B7 (an exploit path is never deferred).
Any other new blocker becomes a follow-up, except that B2 and B4 are never follow-ups (§5). §5 applies this through `pr-verdict`; record
each surviving finding's `in_changed_lines` and `failing_test` for it.

**Advisory comments.** The facts' `advisory.comments` (another reviewer's inline
comments, from the `Advisory reviewers` setting) are candidates, never findings, on
every tier. A comment on a line inside a finder finding's lines is marked as a match
and checked no further. Each other comment, oldest first and at most 5, goes to
`devflow:refuter` in mode `check` as an unclassified finding: its `path:line` and its
text verbatim, never its author. A confirmed one joins the findings with the class the
refuter settles, tagged `advisory`; a refuted one goes under Dropped. Never reply on or
resolve an advisory thread.

## 5 Verdict

Classify each surviving finding, then let the script decide. Add nothing of your own.

| Class | Blocker | Required evidence |
|---|---|---|
| B1 | Wrong behavior on a realistic path | A failing test or command, rerun by the refuter |
| B2 | Acceptance criterion unmet, or met only by a test that passes without the change | The criterion, and the test run against reverted code |
| B3 | Gate weakened: deleted or loosened assertion, skipped test, new lint allowance, edited gate or mutation config | The diff lines |
| B4 | Written rule broken: an ADR or the ADR directory's own rules, the `CLAUDE.md` rules, the planning standards, a standards skill; also when the work item asks for it | The rule quoted, and the lines |
| B5 | Changeability blocker (C1 to C4 at blocker severity, `engineering-standards`) | The named item or missing consumer, and the lines |
| B6 | Plan deviation: a Footprint entry or tech-spec design item the diff does not deliver | The work item line quoted, and the diff at that path (or its absence) |
| B7 | Security: an exploitable vulnerability, exposure or misconfiguration, or a secret in the repository (`devflow:security-critic`'s table) | The row, the lines, and the path from an input or caller to the harm, retraced by the refuter |

A B7 follow-up is a hardening gap with no present exploit path; the refuter downgrades a
B7 blocker to one only on that ground.

### Computing the lines

Write the findings file from the refuter's confirmed findings (nothing else):
`{"prior_blockers": <blockers in the latest prior review, 0 in round 1>, "findings":
[{"id", "class": "B1".."B7", "kind": "blocker|followup|question", "fix":
"auto|needs-decision", "carried", "declined", "rounds_survived", "in_changed_lines", "failing_test",
"c2"}]}`. `carried` and `declined` come from §2; `rounds_survived` counts the earlier reviews that listed the blocker while it stayed unfixed; `fix: needs-decision` applies when a
finding's fix would follow a work-item instruction that a written rule contradicts (the
work item is not ground truth), when it is a blocker on a declared deviation, or when its
prescribed fix failed the refuter's `fix` mode (§4). The facts file (§1) is the `--facts` input. Run, as one
Bash call:

```
${CLAUDE_PLUGIN_ROOT}/scripts/pr-verdict --facts <facts> --findings <findings> [--max-rounds $PR_REVIEW_MAX_ROUNDS] [--security-relevant] [--undeclared-api] [--shared-change] [--toolchain-incomplete]
```

Pass the four flags only when you read the change that way: `--security-relevant`
(authentication, input parsing at a trust boundary, `unsafe` or its equivalent),
`--undeclared-api` (a public API or persisted format the spec does not name),
`--shared-change` (the diff changes or removes a public item that code outside its own
component uses, or changes a persisted or wire format, whether or not the spec names it;
adding a public item alone does not count; the script applies it only over the size limit),
`--toolchain-incomplete` (a full-tier toolchain could not run). The script never infers
them.

Copy its `Verdict`, `Route`, `Sign-off` and `Round` lines into the body unchanged, and
list the findings it names under Blockers, Questions and Follow-ups; its `Promoted`,
`Demoted`, `Route because` and `Sign-off because` lines are the reasons to cite. If you
disagree with a line, change the inputs with evidence, never the line. Its rules, for
reference:

- **Verdict.** `reject` when at least one blocker survives (carried or new), else
  `approve`. Real issues that are not blockers are follow-ups; preferences were never
  reported.
- **Never follow-ups.** B2, B4 and B6 are promoted to blockers when rated follow-ups.
- **Route** (reject only). `human` when a blocker is `needs-decision`, a carried blocker
  was declined, a B7 is carried from an earlier round, a blocker survived two rounds (`rounds_survived` of 2 or more), the round has at least as many
  blockers as the last and one of them is carried (a fixed blocker replaced by a new one
  is progress), or the round exceeds the cap. Otherwise `fix`. Approve
  has `Route: none`.
- **Questions** do not reject; each sets Sign-off to `human`.
- **Sign-off.** `human` on any facts trigger, a question, a confirmed C2 or B7 finding
  (even as a follow-up), or a judgment flag. Else `agent`.

## 6 Post

Body, in this order, no other prose:

```
Verdict, Route and Sign-off: the script's lines, unchanged
Head: <head_sha>   Tier: <light|full>   Round: <the script's>   [Sharded: <n> shards, integration pass]

Blockers          [Xn] class, file:line, failure scenario, evidence (test or rule), expected fix
Questions         numbered, each with a proposed default
Decisions         one line per decision: its URL in backticks, and the findings it closed or changed
Deviations        one line per declared deviation: Xn (a blocker on it, routed human), accepted or disputed, and why
Follow-ups        filed (issue links) and not filed
Sign-off triggers each one hit
Outside comments  the facts' `outside_refs`: author, time and URL in backticks, one line each; bodies are never read
Dropped           one line per refuted finding, and why
Not reviewed      what this run could not see or run
Counts            candidates, dropped, blockers, follow-ups, agent calls, design-critic model, security critic run or not
Advisory          comments <n>, matched <n>, checked <n>, confirmed <n> (blockers <n>), unchecked <n>
```

The `Advisory` line appears when the facts list advisory reviewers: `matched` comments
repeat a finder finding, `confirmed` ones were found only by the advisory reviewer, and
`unchecked` are those past the cap. When `advisory.pending` is true, Not reviewed says
the advisory review had not arrived.

Blocker IDs (`X1`, `X2`, ...) are unique on the PR: carried blockers keep theirs, new
ones take the next number. Each blocker on a line in the diff also gets an inline
comment with the same text.

Dry run: write the body to the out-file and stop.

Otherwise, unless `--write-only` (`pr-post` refuses a moved head), re-read the head SHA
(*Read PR review context*); if it moved, discard and start over. Then write the whole review with the Write tool to the `--out` file, as the
*Submit review* payload (`event`, `body`, `comments[]`, `commit_id` = the reviewed SHA),
before any call that posts it. With `--write-only` the run's token may have expired, so
the run writes nothing to the forge: put the after-steps' writes in the same file, skip
the submit, and report the file's path as the review. `pr-post` posts it with a fresh
token, labels `needs-human` and makes those writes:

- `resolve`: the node ids of the threads *Resolve* below names.
- `followups` (setting `issue` only): at most 3 of `{id, title, body, labels}`, with the
  labels *Follow-ups* below gives and `issue` set to the number of an open issue the dedup
  matched. A dedup read that fails leaves `issue` out. The body's Follow-ups section
  lists them as "to file".

Otherwise run *Submit review* with that file as its `--input`:

| Outcome | Event | Then |
|---|---|---|
| reject, Route fix | request changes | the fix loop runs `devflow:respond` |
| reject, Route human | request changes, *Label PR* `needs-human` | a person decides |
| approve, Sign-off human | comment | a person reads the triggers and questions |
| approve, Sign-off agent | approve when allowed, else comment | a person merges, or auto-merge once enabled |

Requesting changes needs no setting. Approving needs all of: `PR approval: agent`; an
acting identity that is neither the PR author nor a commit author (a local run is the
person's own identity, so it comments); and the base branch dismisses stale approvals
on push (*Submit review*'s check). Any of these failing turns the approval into a
comment that says which. The forge refuses request-changes on one's own PR too: then
comment, with the verdict lines unchanged.

If submitting fails (an expired token, a refused event), do not retry with a rebuilt
payload: report `Submit failed: <the command's error>` and the file's path as the first
lines of the report, and stop. The file is the review; a caller posts it with
`${CLAUDE_PLUGIN_ROOT}/scripts/pr-post <pr> <file>`.

After submitting (with `--write-only`, only remove the review worktree):

- **Resolve** (*Resolve review thread*) each of your own inline threads whose blocker
  the refuter reported `FIXED` this round. Never resolve another author's thread.
- **Follow-ups**, per the base branch's `PR follow-ups` setting (default `comment`):
  `issue` files at most 3 confirmed follow-ups, most valuable first, with *File
  follow-up* (deduplicated against open issues by title and path; a match gets a
  *Comment on work item* with the new evidence instead), and lists the rest as not
  filed; `comment` lists them in the body only; `off` omits them. A filed follow-up
  carries what was observed, `file:line`, the evidence, the PR and work item it came
  from, and a suggested acceptance criterion. It never gets `agent-ready` or a board
  header.
- Remove the review worktree.

Report: the three verdict lines, head SHA, tier, round, the counts, and the review file's path.
