# D0104 moho cuts runner time only where no gate depends on the run

- **Status:** Accepted, 2026-12-27 (moho #1672, #1674, #1676).
- **Decision:**
  - Coverage and benchmarks run once a day on `dev`, and by hand, instead of on every push. Neither gates a merge.
  - Run artifacts are kept 14 days, set on each upload step. The repository-wide retention setting is left alone, because it would also expire the job logs that the run digest and cost reports read.
  - The `Plan` job is folded into `Deny`. Required check names are unchanged, and the jobs that depend on it run even when `Deny` fails, since a skipped required check counts as passing.
  - Workflows are otherwise not merged.
- **Why:** each job is billed in whole minutes, but that rounding was under 20% of billed minutes, so merging workflows would save little and couple their triggers and permissions. The savings are in work that ran often and gated nothing.
- **Evidence:** the moho Actions review of 2026-12-27 (run history and billed-minute estimate); a temporary commit that failed `Deny` still ran `Gate` and left the required check red (moho #1676).
- **Related:** D0108 removes the Metrics workflow, part of the same review.
- **Reopen when:** a coverage or benchmark regression reaches `main` unseen, or someone needs an artifact older than 14 days.
