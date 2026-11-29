# D0054 The chain advancer does not start a card whose footprint overlaps an open PR

- **Status:** Accepted, 2026-11-29 (Justin approved the plan).
- **Decision:** `scripts/chain.sh decide` holds a queued card while an open PR into `dev` changes a path in the card's tech-spec Footprint (paths and globs; the promotion check already requires one), with a comment once, and starts it when that PR merges or closes. A card with no overlap starts as today. Paths under `wiki/` and `_todo/` are excluded from the overlap test: shared wiki pages change by proposal (D0055), and other wiki edits are small.
- **Why:** D0027 relied on planning to give cards unblocked together disjoint footprints; the data shows they overlap in `sim.rs`, `test_support.rs` and `searchlight_rules/src/lib.rs`. Holding a card costs waiting time only when an overlap exists; a conflict costs a resolve run, a CI run and a review.
- **Evidence:** D0052 overlap counts (17 of 21 PRs with a `dev` merge overlapped a file). Not measured: how many overlapping PRs were agent cards against thread PRs; thread PRs never pass the advancer, so this removes only the agent-against-open-PR share.
- **Reopen when:** held cards wait longer than the conflicts they avoid (median wait above a resolve run's 45 min limit), or Footprint is too coarse to test.
