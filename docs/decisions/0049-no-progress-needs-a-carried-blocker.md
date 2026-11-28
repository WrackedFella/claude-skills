# D0049 "No progress" needs a carried blocker, not an equal blocker count

- **Status:** Accepted, 2026-11-28 (Justin approved; claude-skills #145).
- **Decision:** `pr-verdict` routes `human` for no progress only when round 2 or later has at least as many blockers as the last review and one of them is carried. A fixed blocker replaced by a new one routes `fix`. Churn stays bounded by `rounds_survived >= 2` and `PR_REVIEW_MAX_ROUNDS`.
- **Why:** moho #1143: X1 fixed in round 1, a new doc-only B4 (X2) in round 2, 1 blocker against 1 routed `human`. The Engine relay reports the same on #1117 (a new mechanical B6). The old rule treated equal counts as a stall.
- **Evidence:** moho #1143 reviews, `scripts/pr-verdict` line 95 before #145, `tests/pr-verdict.test.sh` cases for carried and replaced blockers.
- **Reopen when:** new blockers keep arriving round after round and reach the cap (the loop spends rounds on churn).
