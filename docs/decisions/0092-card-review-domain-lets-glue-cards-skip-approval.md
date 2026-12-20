# D0092 `Card review: domain` lets glue cards skip approval; domain cards wait for a person

- **Status:** Accepted, 2026-12-19 (Justin approved the proposal in the project thread).
- **Decision:**
  - `Card review` gains a value, `domain`. The Tech Lead, `refine` and `publish` promote a card that passes the promotion checks only when it counts as glue; every other card is handled as under `required`.
  - A card counts as glue when its gate class is `glue` and no path in its tech-spec Footprint matches a `Domain-logic paths` glob in the project's `CLAUDE.md`. A `glue` card with a domain path in its Footprint is a mislabel, treated as `domain` and left unlabeled with the reason.
  - Features and behavioral requirements stay human-approved; a person labels a feature before `refine` runs.
- **Why:** card approval is the human point Justin wants to keep for behavioral work, and relax for glue. The gate class is the Tech Lead's own judgment, so a card could be marked glue to skip review; deriving class from the Footprint with the globs that `merge-eligibility` applies to a diff closes that at promotion. Two backstops stay: `orchestrate` and `pr-review` take the tier from the diff, and `merge-eligibility` derives class from the diff, so a mislabeled card can't merge as glue. A new value on an existing setting adds no mechanism.
- **Evidence:** `merge-eligibility.sh` (class from the diff via the CLAUDE.md globs); tech-lead *Promotion*. No run data yet; the first glue cards promoted under `domain` are the test.
- **Sources:** D0016, D0017, D0027.
- **Reopen when:** a domain-behavior card is promoted as glue, or Footprints stop predicting the diff's class.
