# D0074 Cards are not split, and steps are not moved into narrower sessions, to cut cost

- **Status:** Accepted, 2026-12-27 (the maintainer). Proposed 2026-12-01.
- **Decision:** Three structural ideas are rejected as cost levers; each lists what reopens it. Cost work goes to D0073 and D0075 instead.

  | Idea | Verdict | Why |
  |---|---|---|
  | Smaller cards (split a card to run cheaper) | Rejected, again (D0038) | Fixed floor per card; cost is sublinear in size |
  | One session per orchestrate step, or per-crate builder sessions | Rejected | Folding contexts raised quality; a cold session re-writes the context a resume reads |
  | Bundle small adjacent glue cards into one run | Held, not run | Saves a floor per merged card, but costs review quality; no evidence on pass rate |

  - **Floor.** Tiny cards (12-20 changed lines) cost $1.7-$2.4 of intake, wiki, comment-audit, reviewer and review, against a $3.28 median; by size, <500 lines $3.88, 500-1000 $5.83, >1000 $6.29. Two cards of 400 lines cost about $7.8, one of 800 about $5.8. Splitting always costs more; the size triggers (D0045) split for review, not cost.
  - **Per-step sessions.** D0006: one builder context for tests, implementation, challenges and refactor gave approves 7/10 vs 4/10 and 4 vs 1 on domain cards at +5% to +10% cost. Separate sessions are the split that was removed. Fresh-context steps are already used where blindness is the point (intake, test-critic, reviewer, PR review), and they are write-heavy: intake writes about 56k tokens, a reviewer about 45k, per run.
  - **Orchestrator context.** Median peak 94k, 48 calls, 26% of spend. Hand-backs are small (Agent results are 20% of its 5.1 MB of tool bytes over 51 runs; Explore reports median 12 kB, about 3k tokens, read about 25 more times for under $0.02): trimming them is negligible. Its `Bash` results (53% of bytes, about 53 kB a run) are the part D0036 already targets.
  - **Bundling.** Merging two 400-line glue cards would save about $2 of $7.8 (25%), but D0045 puts review quality falling past 200-400 lines and sign-off at `human` above 400 non-test lines (S47). Untested; no replay set exists for it.
- **Evidence:** D0006 (`fold`, `fold2`), D0038 and `cost-per-item/breakdown.md` sections 2, 5, 6; meter fields of 51 production records (S74).
- **Sources:** S47, S74.
- **Reopen when:** bundling: a canary pair of adjacent glue cards, replayed bundled and split, ends with the bundled pass rate and review verdict equal (standard tier, after the freeze). Per-step sessions: a model change that makes fresh contexts cheaper to start than resumed ones.
