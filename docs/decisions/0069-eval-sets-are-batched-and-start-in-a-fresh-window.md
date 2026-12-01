# D0069 Eval sets test batched changes, bisect only on a regression, and start in a fresh usage window

- **Status:** Accepted, 2026-11-30 (Justin). Applies to manual sets now; the eval queue (D0010) builds it in. Since 2026-12-01 the usage limit is a weekly cap, so "a fresh window" reads "early in the cap week", and the batch is a release (D0077).
- **Decision:**
  - A set tests the merged head of all devflow changes not yet evaluated against the last evaluated SHA. It does not test one change at a time.
  - When the set regresses beyond the noise bar (D0008), bisect by SHA. Otherwise stop: each change is not attributed separately.
  - A change that needs its own verdict before merge (a model or delegation change, D0010's full tier) still gets its own set.
  - Both arms run in the same window, pinned by SHA (`devflow_ref` for each) and graded by the same pr-review. A result is never compared with a set run on another day.
  - A set starts at the top of a fresh 5-hour usage window, with at most one standard set per window.
- **Why:**
  - **Cost.** From 2026-11-17 to 2026-11-30, evals cost about $1,290 API-equivalent: $862 for 334 replays and $430 for 210 review dry runs. Production orchestrate runs over 11-24 to 11-30 cost about $350. Fifteen sets ran one change each between 11-17 and 11-21.
  - **Combined effects.** Prompt changes interact (S70), so a combined test is the honest check. Bisecting only on a regression keeps attribution where it matters.
  - **Drift.** Scores move with infrastructure and time of day (S71). Paired arms on the same cards and in the same window remove card difficulty and drift from the comparison (S69).
  - **Usage limit.** step11 and step11b lost 23 of 62 replays to the usage limit and re-ran them.
- **Evidence:** `EVAL-RECORD`s from 30 `orchestrate-eval.yml` runs and the usage tables of 210 `pr-review.yml` dry runs (S73).
- **Sources:** S1, S69, S70, S71, S73.
- **Reopen when:** a batched set regresses and bisecting costs more than per-change sets would have, twice.
