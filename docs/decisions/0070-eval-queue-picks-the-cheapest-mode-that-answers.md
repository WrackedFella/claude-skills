# D0070 The eval queue picks the cheapest replay mode that answers the change's question

- **Status:** Accepted, 2026-11-30 (Justin). To build with the eval queue (D0010).
- **Decision:** the queue chooses the mode from the changed paths and the PR's declared intent (D0011), on top of the D0010 tiers:
  - **Intake or planning only** (design-critic intake mode, orchestrate step 1, `intake-agree`): `intake_only` replays of the standard set. They stop after step 1, with no gate and no review.
  - **Cost intent:** the smoke set plus the two heaviest cards (today SG-F4-03 and ENG-F48-07), x2. Token medians settle faster than verdicts (D0011).
  - **Anything else:** the D0010 tier.
  - A person can raise the mode with the existing tier label.
- **Why:**
  - **intake_only costs a fraction of a full set.** The intake-only set cost $9.96 for 29 replays; intake2, the full set, cost $75.32 for replays plus $32.87 for review.
  - **The heavy cards decide cost.** Domain replays are about 80% of a standard set. The two heaviest cards reach $14-16 per replay, while glue replays cost about $2.
- **Evidence:** per-set costs in S73.
- **Sources:** S1, S73.
- **Reopen when:** a change run at a reduced mode later shows a regression the reduced mode could not have seen.
