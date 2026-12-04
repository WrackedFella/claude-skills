# D0085 `/doctor prompt-audit` and `/skill-doctor` run once on the plugin before they become a release step

- **Status:** Proposed, 2026-12-04.
- **Decision:**
  - **Trial.** One local run of `/doctor prompt-audit` on `plugins/devflow` (skills, agents, scripts' prompts) and one `/skill-doctor`, from a checkout of `dev`. Output is a diff and a context-cost table, not a commit.
  - **Triage.** Each proposed edit is accepted, rejected or deferred by a reviewer, with the reason. Accepted edits are batched into one pull request into `dev` that declares its areas (D0079); the unit tier runs on the covered paths (D0083), and edits to orchestrate, builder or pr-review prompts wait for the next release's replay set.
  - **Adopt as a release step** only if at least 3 accepted edits reduce words or remove a rule a hook already enforces; otherwise record the result here and stop.
  - **Not on the PR-review grader prompts** until grader calibration is done.
- **Why:** `prompt-audit` flags instructions written for older models and proposes a diff (S90). D0002 and D0076 moved enforcement into hooks, so some prompt prose may now be redundant. It is a lint with no gate to replace, costs one session, and `/skill-doctor` shows what each skill adds to context every turn (S90).
- **Evidence:** none yet; whether `prompt-audit` runs under `claude -p` is unchecked, so the trial is local and interactive.
- **Sources:** S90.
- **Reopen when:** the trial's accepted edits fail the unit tier, or the audit proposes only wording churn (fewer than 3 accepted).
