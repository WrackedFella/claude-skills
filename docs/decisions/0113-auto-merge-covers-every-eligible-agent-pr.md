# D0113 Auto-merge covers every eligible agent PR, domain included

- **Status:** Accepted, 2026-12-19 (the maintainer confirmed `PR_AUTOMERGE=all`). Extends D0017, which started with glue.
- **Decision:** moho's `PR_AUTOMERGE` is `all`. A person sees only the PRs that carry a question or a sign-off trigger. A daily report lists what merged (moho #1645).
- **Why:** D0017's bar for widening was met: more than 10 automatic merges, no revert and a green `dev`. The merges a person still did were stopped by sign-off triggers and conflicts, not by the switch (D0093, D0094).
- **Evidence:** 25 agent PRs merged automatically from 2026-11-25 to 2026-12-04, 21 glue and 4 domain, with no revert.
- **Related:** D0110 (approved text), D0111 (review gate).
- **Reopen when:** an automatic merge is reverted or leaves `dev` red.
