# Runtimes

The same skills run in four places. They differ in how devflow is delivered, what
tooling exists, and whether the board is reachable.

| Runtime | Start | devflow comes from | Board | Notes |
|---|---|---|---|---|
| Local terminal | Slash commands | The project's `.claude/settings.json` | Reachable with `gh` `project` scope | Project hooks (formatting, gate on stop) apply |
| Cloud thread | Slash commands in a Claude Code Project | Environment setup (user-scope install) or a linked checkout of this repo | Usually unreachable | Fresh clone and own branch per thread; project hooks and plugin settings do not load |
| GitHub Actions run | Label `agent-ready` or manual dispatch | The runner's own install, typically the marketplace default branch | Unreachable with the default app token | Unattended; bounded by time and turn limits |
| Comment-triggered run | A `@claude` comment by a repository owner, member or collaborator | As the Actions run | As the Actions run | Small jobs, such as resolving a PR's merge conflict; an `@claude /devflow:respond` comment runs the respond skill, `@claude /devflow:pr-review` the review skill |

## Cloud threads

- **Plugin delivery.** Plugins enabled in a repository's `.claude/settings.json` are not
  loaded. The environment's setup script installs devflow at user scope from the default
  branch. The script runs only when the environment's snapshot is built (when the script
  changes, or after a few days), not per session, so a merge to `main` reaches threads only
  after a rebuild. Bumping the script's `devflow-stamp:` line forces one
  ([Getting started](getting-started.md#7-set-up-the-cloud-environment-optional)).
- **Stale-plugin warning.** The `SessionStart` hook
  ([`version-check`](../plugins/devflow/scripts/version-check)) compares the loaded plugin
  with the default branch and, when they differ, tells the user and the model which files
  differ and how to refresh. A session can't reload its plugin, so it asks before starting
  a devflow skill or agent on the old version.
- **Toolchain on demand.** The environment setup command from the
  [project contract](project-contract.md) installs the build toolchain. Threads that only
  edit text skip it and start faster.
- **No board.** GraphQL and Projects v2 are blocked, so `scripts/board` fails. Skills
  skip board steps ([Board](board.md#unreachable-board)); automation outside the thread
  moves Status instead.
- **MCP servers** start before a thread runs anything and are not restarted, so a
  server that needs installing must install itself on launch.
- **Everything unpushed is lost** if the sandbox cannot resume; skills push after each commit.

## Unattended runs

A runner (for example `claude-code-action`) reacts to a label and invokes a skill:

| Trigger | Skill |
|---|---|
| `agent-ready` on a `feature` issue | `/devflow:refine <issue>` |
| `agent-ready` on any other issue | `/devflow:orchestrate <issue>` |

- Projects with an `Acceptance command` need a browser on the runner (for Playwright,
  `npx playwright install --with-deps chromium`, cached) and allow-list entries for the
  app start, acceptance and app stop commands and `scripts/e2e-guard`. Keep the
  acceptance runner's traces on failure and upload them, with `/tmp/devflow-acceptance/`
  (the acceptance reviewer's evidence), as a run artifact. The acceptance reviewer also
  needs `playwright-cli` on the runner and in its allow-list.
- Headless runs match Bash commands against the allow-list by prefix, so `orchestrate` and `respond` issue one command per call; a compound is denied unless every part is allowed, and each denial costs a turn.
- Plugin hooks load wherever the plugin does, including a user-scope install in a cloud thread. The `SessionStart` hook (`version-check`) skips GitHub Actions, which installs the default branch per run. The `Stop` hook ([`step-check`](../plugins/devflow/scripts/step-check)) enforces only in a headless run (`GITHUB_ACTIONS=true`, `TF_BUILD=True`, `claude -p`, or `DEVFLOW_HEADLESS=true` for another unattended runner); it needs `jq` on the runner. Run it on an execution log (`step-check <log>`) to score a finished run. A second `Stop` hook ([`gate-hook`](../plugins/devflow/scripts/gate-hook)) runs in every runtime but only when the project sets `Stop gate: on`: it runs the `Gate command` when source changed and blocks the stop once on red. A third ([`review-check`](../plugins/devflow/scripts/review-check)) blocks a headless `pr-review --out` run that stops before writing its review, up to `DEVFLOW_STOP_BLOCKS` times; the caller's own check still fails a run with no review ([D0120](../docs/decisions/0120-a-headless-review-does-not-end-without-its-review-file.md)). A `PreToolUse` hook on Bash ([`bash-guard`](../plugins/devflow/scripts/bash-guard)) turns a denied heredoc, interpreter, recursive `rm`, `cp`/`mv`, output redirection, environment probe or out-of-tree search into a denial that names the replacement. A `PreToolUse` hook on Bash and PowerShell ([`process-guard`](../plugins/devflow/scripts/process-guard)), active in every runtime, denies stopping a process by name, by a typed PID or by PIDs from a process listing; a kill by a PID the command kept in a variable passes ([D0063](../docs/decisions/0063-agents-stop-only-processes-they-started.md)). The hooks append their decisions to the file named by `DEVFLOW_HOOK_LOG`; the workflow prints it to the job log, since the job summary overflows at 1 MiB.
- The `step-check` hook blocks a stop up to `DEVFLOW_STOP_BLOCKS` times (default 3). It pushes the work branch at every stop; `DEVFLOW_RESCUE_TOKEN` names a token that outlives the run, used when the push or pause fails with the first one.
- Headless runs force foreground subagents. Parallel implementer calls issued in one message run concurrently where the host allows and serially otherwise; correctness does not depend on concurrency, only wall-clock does.
- Only the default app token is available; no board access.
- One run per issue at a time; refine needs a shorter budget than orchestrate.
- Run output lives in the runner's logs or step summary, not in the issue, except a pause.
- **Pause and resume.** A run that needs a person's answer comments its questions on the
  issue, labels it `agent-paused` and stops. A comment starting with `Resume` from an owner, member or collaborator
  makes the runner start the same skill again; other comments do not. Intake removes the label, reads the answers (every comment since the pause, the Resume comment included) and continues from the pushed
  branch or published cards. PR-side runs (`respond`, `pr-review`) reply on the PR, and an `@claude`
  comment resumes them. The runner must start on issue comments whose body starts with `Resume` for this to work.
- **Notifying the person.** A label or a bot comment that mentions no one may notify no one. Moho runs `ask-owner.yml` after its question-raising workflows, which mentions the repository owner when an item starts waiting for them ([D0117](../docs/decisions/0117-a-workflow-mentions-the-owner-when-an-item-waits.md)).
- **Long reviews.** App installation tokens last an hour. Run `pr-review` with `--out <file> --write-only`, then post with `scripts/pr-post <pr> <file>` in a step whose token was created just before it; `pr-post` skips a head that moved, labels `needs-human` for `Route: human`, files the review's follow-ups and resolves its fixed threads ([D0115](../docs/decisions/0115-a-write-only-review-leaves-every-forge-write-to-pr-post.md)).
- Workflow file edits need a human merge.
- Under `Card review: required`, a human applies `agent-ready` to each card; under
  `not required` (or `domain`, for glue cards), the Tech Lead, `refine` and `publish` apply it to cards that pass the promotion checks and the runner
  dispatches a run per card.

## Status automation

With no board access from agents, a workflow (for example Moho's Board sync action) reacts to events and moves Status forward
only: label on a work item or draft PR → In progress; PR ready for review → In review;
merged PR or closed issue → Done. Humans set Ready and Agent-eligible, unless the project's automation applies them from the [board header](board.md#board-header).

Runtimes that use `Tracker: azure-devops` need the `az` CLI with the `azure-devops` extension and credentials for the organization; the GitHub Actions rows apply only to GitHub projects. Commands are in [operations](../plugins/devflow/operations.md) and are Unverified.

## Why

Decision records behind this page:

| Choice | Record |
|---|---|
| Plugin delivery to cloud environments | [D0023](../docs/decisions/0023-stale-plugin-check.md), [D0024](../docs/decisions/0024-cloud-refresh-needs-one-tap.md) |
| A paused run restarts only on `Resume` | [D0026](../docs/decisions/0026-resume-needs-a-resume-comment.md) |
| Headless hook coverage, pushes and denials | [D0089](../docs/decisions/0089-the-step-check-net-covers-every-headless-run-not-only-actions.md), [D0090](../docs/decisions/0090-post-run-push-and-guard-coverage-from-field-runs.md), [D0098](../docs/decisions/0098-a-failed-stop-push-retries-with-a-job-lifetime-token-and-the-pause-names-what-the-remote-holds.md), [D0059](../docs/decisions/0059-denied-commands-get-a-corrective-denial-and-the-hooks-leave-evidence.md) |
| Processes are stopped only by their starter | [D0063](../docs/decisions/0063-agents-stop-only-processes-they-started.md) |
| Resume after a usage limit | [D0032](../docs/decisions/0032-pr-review-resumes-after-usage-limit.md) |
