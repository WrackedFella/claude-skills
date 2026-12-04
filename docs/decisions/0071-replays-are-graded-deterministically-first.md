# D0071 Replays are graded by deterministic checks first; the model review grades only what passes them

- **Status:** Accepted, 2026-11-30 (Justin). To build in moho `orchestrate-eval.yml`.
- **Decision:**
  - A replay is sent to the pr-review dry run only when its gate passes and it has commits.
  - A gate-fail or no-output replay is scored from the deterministic graders (gate, held-out tests, reference test names) with no model review.
  - Glue replays are reviewed at the light tier.
  - Both arms of a set use the same grading, so a change to it starts a new baseline. Set reports before this change are not compared with sets after it.
- **Why:**
  - **Grading is a large share of cost.** It is about 30% of a standard set (fold: $24 of about $82), all Opus.
  - **Reviewing a red gate adds nothing.** A review of a replay whose gate failed cannot change its cause class: `eval-score.sh` classes it `gate-fail` before reading the review.
  - **Prefer code graders.** Anthropic's guidance is to prefer code-based graders and keep model judges for what they can't check (S1).
- **Evidence:** S73. The cause order is in `scripts/eval-score.sh report` (limited, paused, no-output, gate-fail, then the review).
- **Sources:** S1, S73.
- **Reopen when:** light-tier grading of glue disagrees with full-tier grading on a rereview of the same heads more often than the review's own flip rate.
