# Decision log

Process decisions for devflow, each with the evidence and sources behind it, so a
decision can be re-examined later without re-deriving it. One file per decision;
[sources.md](sources.md) is the shared bibliography and lists which decisions cite
each source.

Any decision about how the workflow runs gets a record, in the PR that makes the
change, or in a claude-skills PR when the change is in a consuming repository or is a
setting with no PR. This covers skills, agents, hooks, gates, CI, run options and
merge rules, not only research spikes. A change that alters what a wiki page describes
updates that page in the same PR; for a change made outside this repository, the PR
that records the decision updates this wiki.

A record states the decision, the evidence (eval sets, runs, PRs), the sources, and
the condition that would reopen it. A decision that is replaced keeps its file with
status `Superseded by DNNNN`; the replacement links back.

Status is `Proposed` until the change is in effect. The PR that implements a decision sets it `Accepted` in the record and the index, citing that PR; a decision with no code or setting to merge is `Accepted` when the person accepts it. `Rejected` and `Superseded by DNNNN` are set the same way.

| ID | Decision | Status | Date |
|---|---|---|---|
| [D0001](0001-quality-before-cost.md) | Quality gains are adopted at modest cost; cost cuts are a nice-to-have | Accepted | 2026-11-21 |
| [D0002](0002-step-compliance-is-a-hook.md) | Mandatory orchestrate steps are enforced by a Stop hook, not prose | Accepted | 2026-11-18 |
| [D0003](0003-orchestrator-on-sonnet.md) | The orchestrator runs on Sonnet; Opus is not adopted | Accepted | 2026-11-19 |
| [D0004](0004-intake-conformance-check.md) | Intake pauses only on review-rejecting conflicts two critic runs agree on | Accepted | 2026-11-20 |
| [D0005](0005-step-11-reviewer.md) | Step 11 stays `devflow:reviewer` | Accepted | 2026-11-20 |
| [D0006](0006-builder-fold.md) | One builder agent carries an item test-first, behind a test guard | Accepted | 2026-11-21 |
| [D0007](0007-pr-review-critic-on-opus.md) | The PR-review design critic runs on Opus on every tier | Accepted | 2026-11-16 |
| [D0008](0008-eval-noise-bar.md) | Eval gaps of one run per set are noise | Accepted (amended by D0081) | 2026-11-18 |
| [D0009](0009-eval-optimization-done-line.md) | The eval-optimization effort ends with the #86 decision | Accepted | 2026-11-21 |
| [D0010](0010-evals-gate-before-merge.md) | devflow changes are evaluated before merge, on a change-gated queue | Accepted | 2026-11-21 |
| [D0011](0011-intent-based-keep-rule.md) | One replay set, two reports, a keep rule fixed by declared intent | Accepted | 2026-11-21 |
| [D0012](0012-lanes-measure-first.md) | Lighter per-card lanes wait on per-step data from normal runs | Accepted | 2026-11-21 |
| [D0013](0013-claude-skills-ci.md) | claude-skills gets deterministic CI on pull requests and an eval-tier label | Accepted | 2026-11-21 |
| [D0014](0014-rulesets-in-both-repos.md) | Branch rules are rulesets in both repositories | Accepted | 2026-11-21 |
| [D0015](0015-moho-ruleset-per-branch.md) | moho's rulesets match each branch's role | Accepted | 2026-11-21 |
| [D0016](0016-agents-may-merge.md) | Agents may merge once automated checks and review pass | Accepted | 2026-11-21 |
| [D0017](0017-agent-merge-step.md) | The PR review workflow merges an eligible agent PR, pinned to the reviewed SHA | Accepted | 2026-11-21 |
| [D0018](0018-skill-scripts-on-allow-list.md) | Every script a skill calls is on the runner's allow-list, and deciding scripts are checked | Accepted | 2026-11-23 |
| [D0019](0019-fix-loop-under-test-guard.md) | The review fix loop runs under the test guard | Accepted | 2026-11-23 |
| [D0020](0020-verdict-from-a-script.md) | The PR review's verdict lines are computed by a script | Accepted | 2026-11-24 |
| [D0021](0021-wiki-does-not-restate-skills.md) | The wiki explains and links; it does not restate a skill's procedure | Accepted | 2026-11-23 |
| [D0022](0022-entry-point-skills-not-model-invocable.md) | Entry-point skills start only when named; plugin agents carry no hooks | Accepted | 2026-11-24 |
| [D0023](0023-stale-plugin-check.md) | A SessionStart hook reports a stale devflow; a cloud environment refreshes by a setup-script change | Accepted | 2026-11-23 |
| [D0024](0024-cloud-refresh-needs-one-tap.md) | Nothing outside a session can refresh a cloud environment's devflow; staleness is detected and a stamp bump is one approval | Accepted | 2026-11-23 |
| [D0025](0025-advisory-reviewer-comments-go-to-the-refuter.md) | An advisory reviewer's comments are candidates for the refuter, never findings; the trial counts what only it found | Accepted | 2026-11-24 |
| [D0026](0026-resume-needs-a-resume-comment.md) | A paused run restarts only on a comment starting with `Resume` | Accepted | 2026-11-24 |
| [D0027](0027-chains-are-queued-dependencies.md) | A chain is the set of queued cards over their issue dependencies | Accepted | 2026-11-25 |
| [D0028](0028-chain-advances-on-events-with-a-cron-backstop.md) | A chain advances on issue events, with a cron backstop, through one deterministic script | Accepted | 2026-11-25 |
| [D0029](0029-chain-cards-merge-into-dev.md) | Chain cards merge into the base branch one by one; no chain branch, no stacked PRs | Accepted | 2026-11-25 |
| [D0030](0030-chain-stops-at-human-driven-cards.md) | A chain stops at a human-driven card and runs at most a set number of cards at once | Accepted | 2026-11-25 |
| [D0031](0031-conflicts-resolved-only-when-present.md) | An agent PR's conflict with the base is resolved by a run only when one exists | Accepted | 2026-11-25 |
| [D0032](0032-pr-review-resumes-after-usage-limit.md) | A PR review the usage limit cut off is dispatched again after the reset | Accepted | 2026-11-26 |
| [D0033](0033-run-records-stay-otel-is-a-pilot.md) | Run records stay the per-issue usage source; OpenTelemetry export is piloted for what they cannot see | Accepted | 2026-12-19 |
| [D0034](0034-otel-pilot-privacy-and-backend.md) | The OpenTelemetry pilot exports metrics and API events only, to Grafana Cloud Free | Accepted | 2026-12-19 |
| [D0035](0035-cost-work-targets-the-heaviest-steps.md) | Cost work targets the builder, orchestrator loop and intake first | Accepted | 2026-12-27 |
| [D0036](0036-cut-early-tool-output-and-scope-agent-context.md) | Context cuts target early tool output, re-reads and critic context | Proposed | 2026-11-27 |
| [D0037](0037-later-review-rounds-read-the-delta.md) | PR-review rounds 2+ read the delta | Rejected | 2026-11-30 |
| [D0038](0038-cost-levers-held-back.md) | Cost levers held back until evidence supports them | Accepted | 2026-12-27 |
| [D0039](0039-no-third-party-context-compressors.md) | No third-party output compressor, prompt proxy or compression MCP is adopted | Accepted | 2026-12-27 |
| [D0040](0040-measure-cache-misses-and-tool-bytes.md) | Measure cache misses and tool-result bytes per tool before any new cut | Accepted | 2026-11-27 |
| [D0041](0041-trim-by-hook-not-by-prose.md) | Context trimming is a devflow hook on documented seams, scoped by D0040's data | Proposed | 2026-11-27 |
| [D0042](0042-code-index-and-harness-tools-not-adopted.md) | Code-index MCPs and alternative harnesses are not adopted; GitNexus licence flagged | Accepted | 2026-12-27 |
| [D0043](0043-gitnexus-stays-as-a-quality-tool.md) | GitNexus stays as an impact-analysis tool, not a context-saving one | Superseded by D0060 | 2026-11-27 |
| [D0044](0044-settings-only-context-cuts-not-adopted.md) | `bashOutputMaxChars` and `--exclude-dynamic-system-prompt-sections` are not adopted on smoke evidence | Accepted | 2026-12-27 |
| [D0045](0045-card-prs-keep-their-own-review.md) | Card PRs keep their own review; feature-branch batching is not adopted as the default | Accepted | 2026-11-27 |
| [D0046](0046-test-batched-review-by-replay.md) | A feature-level review is tested by replaying merged features through the dry-run review | Accepted; one-feature result recorded | 2026-11-27 |
| [D0047](0047-declared-deviations-route-to-a-person.md) | A blocker on a declared deviation routes to a person unless its reason is refuted by a run; the fix loop never applies the rest | Accepted | 2026-11-28 |
| [D0048](0048-prescribed-fix-is-run-before-it-is-required.md) | A review's prescribed fix is run against the PR's tests before it is required | Accepted | 2026-11-28 |
| [D0049](0049-no-progress-needs-a-carried-blocker.md) | "No progress" needs a carried blocker, not an equal blocker count | Accepted | 2026-11-28 |
| [D0050](0050-eval-branches-are-swept-on-a-schedule.md) | Eval branches are swept on a schedule, not by hand | Accepted | 2026-11-29 |
| [D0051](0051-a-run-ends-with-a-pr-or-a-pause.md) | A headless orchestrate run ends with an open PR or a pause | Accepted | 2026-11-29 |
| [D0052](0052-feature-branches-do-not-fix-merge-churn.md) | Per-feature integration branches are not the default; cut churn at the review and the start | Accepted | 2026-11-29 |
| [D0053](0053-a-conflict-is-not-a-review-blocker.md) | A conflict is not a review blocker, and a merge of `dev` that adds nothing keeps its verdict | Accepted | 2026-11-29 |
| [D0054](0054-footprint-aware-start.md) | The chain advancer does not start a card whose footprint overlaps an open PR | Accepted | 2026-11-29 |
| [D0055](0055-shared-wiki-pages-change-by-proposal.md) | A PR proposes changes to a shared wiki page; a scheduled run folds them in | Accepted | 2026-11-29 |
| [D0056](0056-headless-runs-pause-instead-of-ending-silently.md) | A headless run that cannot ship pauses, and a stop loses nothing | Accepted | 2026-11-30 |
| [D0057](0057-chain-slots-count-active-items-and-start-by-priority.md) | The chain's run cap counts items that occupy a run, and free slots go to the highest priority | Accepted | 2026-11-30 |
| [D0058](0058-outside-content-is-data-and-never-reaches-a-skill.md) | Outside comments never reach a skill; only owner, member and collaborator content is trusted | Accepted | 2026-11-30 |
| [D0059](0059-denied-commands-get-a-corrective-denial-and-the-hooks-leave-evidence.md) | A denied command returns its replacement, and each hook stop leaves evidence in the job log | Accepted | 2026-11-30 |
| [D0060](0060-gitnexus-is-removed.md) | GitNexus is removed from devflow and moho; nothing replaces it | Accepted | 2026-11-30 |
| [D0061](0061-pr-review-writes-the-review-to-a-file-and-the-workflow-posts-it.md) | pr-review writes its review to a file first; the workflow can post it with a fresh token | Accepted | 2026-11-30 |
| [D0062](0062-security-is-its-own-finder-and-blocker-class.md) | Security is its own PR-review finder and blocker class (B7) | Accepted | 2026-12-27 |
| [D0063](0063-agents-stop-only-processes-they-started.md) | Agents stop only processes they started, enforced by a hook | Accepted | 2026-11-30 |
| [D0064](0064-path-settings-and-comment-references-are-checked.md) | Path settings and comment references are checked by scripts, not prose | Accepted | 2026-11-30 |
| [D0065](0065-setup-skill-writes-the-baseline-and-the-gate-runs-at-stop.md) | A setup skill writes devflow's baseline into a repository, and the gate runs at Stop | Accepted | 2026-11-30 |
| [D0066](0066-spend-backend-is-grafana-cloud-free.md) | The spend dashboard stays on Grafana Cloud Free; a local stack is not the default; history lives in run records | Accepted | 2026-12-19 |
| [D0067](0067-progress-dashboard-is-project-views-first.md) | Work progress is shown by saved GitHub Project views first; a custom page is built only for what they cannot show | Superseded by D0068 | 2026-11-30 |
| [D0068](0068-progress-dashboard-is-a-pages-snapshot-with-a-json-contract.md) | Work progress is a scheduled JSON snapshot with a Pages view; supersedes D0067 | Accepted | 2026-11-30 |
| [D0069](0069-eval-sets-are-batched-and-start-in-a-fresh-window.md) | Eval sets test batched changes, bisect only on a regression, and start in a fresh usage window | Accepted | 2026-11-30 |
| [D0070](0070-eval-queue-picks-the-cheapest-mode-that-answers.md) | The eval queue picks the cheapest replay mode that answers the change's question | Accepted | 2026-11-30 |
| [D0071](0071-replays-are-graded-deterministically-first.md) | Replays are graded by deterministic checks first; the model review grades only what passes them | Accepted | 2026-11-30 |
| [D0072](0072-replays-cannot-reach-the-merged-answer.md) | Replays cannot reach the merged answer, and a replay that did is flagged | Accepted | 2026-11-30 |
| [D0073](0073-builder-cache-rewrites-are-timed-before-any-cost-change.md) | Builder cache rewrites are timed against tool gaps before any cost change is built | Proposed | 2026-12-01 |
| [D0074](0074-cards-are-not-split-or-run-in-narrower-sessions-for-cost.md) | Cards are not split, and steps are not moved into narrower sessions, to cut cost | Accepted | 2026-12-27 |
| [D0075](0075-scoped-loop-and-ranged-reads-queued-after-the-freeze.md) | A scoped test loop and ranged reads in the builder are queued for a standard-tier run after the freeze | Proposed | 2026-12-01 |
| [D0076](0076-a-red-or-unrun-gate-at-ship-is-a-pause.md) | A red or unrun gate at ship is a pause | Accepted | 2026-12-01 |
| [D0077](0077-only-a-prompt-that-invokes-orchestrate-makes-a-run-an-orchestrate-run.md) | Only a prompt that invokes orchestrate makes a run an orchestrate run | Accepted | 2026-12-01 |
| [D0078](0078-an-approving-review-dismisses-the-reviewers-earlier-changes-requests.md) | An approving review dismisses the reviewer's earlier changes requests | Accepted | 2026-12-01 |
| [D0079](0079-devflow-changes-integrate-on-dev-and-release-in-batches.md) | devflow changes integrate on `dev` and reach `main` in evaluated batches; hotfixes only for live breakage | Accepted | 2026-12-01 |
| [D0080](0080-agent-comments-never-write-a-literal-claude-mention.md) | Agent comments never write a literal `@claude` mention | Accepted | 2026-12-01 |
| [D0081](0081-measured-eval-noise-floor.md) | Measured eval noise floor: a standard set detects only pass gaps of 3 of 10 and cost shifts beyond ±13% | Accepted | 2026-12-02 |
| [D0082](0082-plugin-eval-is-tested-as-a-unit-tier-before-adoption.md) | `claude plugin eval` is a unit tier for skills the replays never load | Accepted | 2026-12-04 |
| [D0083](0083-the-unit-eval-runs-on-covered-changes-and-every-release.md) | The unit eval runs on pull requests that touch what it covers, and on every release | Accepted | 2026-12-04 |
| [D0084](0084-anthropic-builtins-are-called-or-mined-never-swapped-for-a-gated-role.md) | Anthropic built-ins and marketplace plugins are called or mined, and none replaces a gated devflow role | Accepted | 2026-12-27 |
| [D0085](0085-prompt-audit-and-skill-doctor-run-once-on-the-plugin.md) | `/doctor prompt-audit` and `/skill-doctor` run once on the plugin before they become a release step | Accepted | 2026-12-04 |
| [D0086](0086-advisor-tool-is-tested-on-the-orchestrator-as-a-cost-and-quality-lever.md) | The advisor tool is tested on the orchestrator as a cost and quality lever | Accepted | 2026-12-04 |
| [D0087](0087-review-toolkit-rubrics-are-mined-into-test-critic-first.md) | `pr-review-toolkit` rubrics are mined into `test-critic` first; the PR-review prompts wait | Accepted | 2026-12-04 |
| [D0088](0088-claude-security-is-not-referenced-and-security-guidance-stays-local.md) | `claude-security` is not referenced from devflow, and `security-guidance` stays a local-session choice | Superseded by D0114 | 2026-12-27 |
| [D0089](0089-the-step-check-net-covers-every-headless-run-not-only-actions.md) | The `step-check` Stop hook enforces in every headless run, not only in Actions | Accepted | 2026-12-04 |
| [D0090](0090-post-run-push-and-guard-coverage-from-field-runs.md) | The workflow pushes the work branch after the run, and bash-guard covers the denials field runs still made | Accepted | 2026-12-04 |
| [D0091](0091-refactor-items-swap-the-tdd-steps-for-a-behavior-guard.md) | A refactor item swaps the red-green steps for a behavior guard; only a person sets the kind | Accepted | 2026-12-04 |
| [D0092](0092-card-review-domain-lets-glue-cards-skip-approval.md) | `Card review: domain` lets glue cards skip approval; domain cards wait for a person | Accepted | 2026-12-19 |
| [D0093](0093-gate-list-additions-and-cargo-lock-only-changes-are-not-sign-off-triggers.md) | A gate-list addition and a Cargo change with no new external package are not Sign-off triggers | Accepted | 2026-12-19 |
| [D0094](0094-large-diffs-are-reviewed-in-shards-not-signed-off-by-size.md) | A diff past the size limit is reviewed in shards plus an integration pass, behind a setting | Accepted | 2026-12-27 |
| [D0095](0095-pr-facts-ignores-the-review-gate-status.md) | `pr-facts` does not count the `Review gate` status as CI | Accepted | 2026-12-20 |
| [D0096](0096-pr-post-retries-a-forge-5xx-and-keeps-an-unposted-review.md) | `pr-post` retries a forge 5xx and keeps an unposted review | Accepted | 2026-12-21 |
| [D0097](0097-the-step-check-hook-blocks-each-stop-up-to-a-cap.md) | The step-check hook blocks each stop until the steps are done, up to a cap of three | Accepted | 2026-12-21 |
| [D0098](0098-a-failed-stop-push-retries-with-a-job-lifetime-token-and-the-pause-names-what-the-remote-holds.md) | A failed stop push retries with a job-lifetime token and the pause names what the remote holds | Accepted | 2026-12-22 |
| [D0099](0099-respond-pushes-a-failing-test-commit-only-with-its-fix.md) | `respond` pushes a failing-test commit only with its fix | Accepted | 2026-12-26 |
| [D0100](0100-a-decision-comment-reopens-a-reviewed-head.md) | A person's `Decision` comment reopens a reviewed head, and only the refuter reads it | Accepted | 2026-12-26 |
| [D0101](0101-a-mutant-is-equivalent-only-after-the-input-that-would-kill-it-is-sought.md) | A mutant is equivalent only after the input that would kill it has been sought | Accepted | 2026-12-26 |
| [D0102](0102-step-check-reads-the-gate-class-and-kind-only-from-the-fetched-work-item.md) | `step-check` reads the gate class and kind only from the fetched work item | Accepted | 2026-12-27 |
| [D0103](0103-a-large-diff-that-changes-a-shared-interface-or-format-needs-a-person.md) | A large diff that changes a shared interface or a persisted format needs a person | Accepted | 2026-12-27 |
| [D0104](0104-runner-time-is-cut-only-where-nothing-gates.md) | moho cuts runner time only where no gate depends on the run | Accepted | 2026-12-27 |
| [D0105](0105-non-domain-mutation-testing-runs-as-a-nightly-slice.md) | Mutation testing outside the domain paths runs as a nightly slice | Accepted | 2026-12-27 |
| [D0106](0106-actions-are-pinned-except-claude-code-action.md) | Actions are pinned to commits; `claude-code-action` stays on its moving tag | Accepted | 2026-12-27 |
| [D0107](0107-each-role-uses-the-latest-model-of-its-family.md) | Each role uses the latest released model of its family | Accepted | 2026-12-25 |
| [D0108](0108-new-functions-over-100-lines-fail-the-gate.md) | New functions over 100 lines fail the gate; complexity scores do not gate | Accepted | 2026-12-27 |
| [D0109](0109-refactoring-candidates-are-listed-weekly.md) | Refactoring candidates are listed weekly and file nothing | Accepted | 2026-12-27 |
| [D0110](0110-a-thread-merges-the-text-the-user-approved.md) | A thread merges text the user approved in it | Accepted (amended by D0126) | 2026-12-27 |
| [D0111](0111-merging-into-dev-needs-a-review-verdict-on-the-head.md) | Merging into `dev` needs a review verdict on the current head, and the review starts when CI completes | Accepted | 2026-12-19 |
| [D0112](0112-the-workflow-finishes-what-a-long-run-could-not.md) | The workflow finishes what a run over the token's hour could not | Accepted | 2026-12-27 |
| [D0113](0113-auto-merge-covers-every-eligible-agent-pr.md) | Auto-merge covers every eligible agent PR, domain included | Accepted | 2026-12-19 |
| [D0114](0114-claude-security-may-be-run-and-called-but-not-copied.md) | `claude-security` may be run and called, but none of it is copied here; `security-guidance` stays a local-session choice | Accepted | 2026-12-27 |
| [D0115](0115-a-write-only-review-leaves-every-forge-write-to-pr-post.md) | A write-only review leaves every forge write to pr-post | Accepted | 2026-12-28 |
| [D0116](0116-a-run-past-the-token-hour-is-covered-call-by-call.md) | A run past the token's hour is covered call by call, not by a longer token | Accepted | 2026-12-28 |
| [D0117](0117-a-workflow-mentions-the-owner-when-an-item-waits.md) | A workflow mentions the owner when an item starts waiting for them | Accepted | 2026-12-29 |
| [D0118](0118-no-pre-pr-review-finding-is-left-open.md) | No pre-PR review finding is left open, and fixes are re-checked | Accepted | 2026-12-29 |
| [D0119](0119-spec-check-before-the-build.md) | A script checks each card for callers and ADR rules before the build | Accepted | 2026-12-29 |
| [D0120](0120-a-headless-review-does-not-end-without-its-review-file.md) | A headless PR review does not end without its review file | Accepted | 2027-01-02 |
| [D0121](0121-a-workflow-starts-the-all-os-ci-run-a-build-asks-for.md) | A workflow starts the all-OS CI run that an unattended build asks for | Accepted | 2027-01-02 |
| [D0122](0122-an-agent-merge-waits-for-every-ci-run-on-the-head.md) | An agent merge waits for every CI run on the head | Accepted | 2027-01-02 |
| [D0123](0123-a-comment-only-fix-is-reviewed-on-the-same-head.md) | A fix that needed only a work-item comment is reviewed on the same head | Accepted | 2027-01-02 |
| [D0124](0124-shared-wiring-files-do-not-hold-a-queued-card.md) | Shared wiring files do not hold a queued card | Accepted | 2027-01-02 |
| [D0125](0125-planning-does-not-order-cards-on-shared-wiring-files.md) | Planning does not order cards that share only wiring files | Accepted | 2027-01-02 |
| [D0126](0126-approved-wording-merges-wherever-it-was-approved.md) | Approved wording merges wherever and whenever it was approved | Proposed | 2027-01-02 |
