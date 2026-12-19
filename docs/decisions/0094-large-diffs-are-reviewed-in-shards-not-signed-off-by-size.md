# D0094 A diff past the size limit is reviewed in shards plus an integration pass, behind a setting

- **Status:** Proposed, 2026-12-19 (Justin approved building it; it stays `off` in moho until a release set passes). Builds on D0045, which still stands.
- **Decision:**
  - `pr-facts` partitions the changed source files into shards of at most `SIZE_LIMIT` (400) lines by directory, splitting a directory one level further when it is over the limit, and packs neighbours. With `Sharded review: on` (or `DEVFLOW_SHARDED_REVIEW=on`) and a diff up to 3000 lines whose every shard fits, no size trigger is raised and the facts carry `sharded: true` and `shards`.
  - `pr-review` runs its finders once per shard, each reporting only findings in its shard, then one `design-critic` `Mode: integration` pass over what crosses shard boundaries. A file over 400 lines on its own is cut into head-side line ranges (`path#from-to`) so it fits too; a wholly deleted file over 400 lines, or a diff over 3000, still sets `Sign-off: human`.
  - The setting defaults to `off`. moho turns it `on` only after the release eval passes.
- **Why:** D0045 ties the limit to detection falling past 200 to 400 lines per read. Raising the limit contradicts that; keeping each read within it and covering the seams with a separate pass respects it. 23 of 44 moho `Sign-off: human` reviews since 2026-11-25 had the size trigger, 10 had no other.
- **Proof before `on`:** replay `pr-review` dry runs on the ten size-only PRs (moho #1008, #1092, #1252, #1296, #1305, #1364, #1365, #1392, #914, #995) with `DEVFLOW_SHARDED_REVIEW=on`, and a large diff with a seeded defect in one shard and one across two shards. Keep when the seeded defects are found, verdicts agree with the unsharded reviews on every case that had a blocker, and cost per PR stays under the sum of per-shard reviews.
- **Evidence:** D0045; moho reviews 2026-11-25 to 2026-12-19; `tests/pr-facts.test.sh`.
- **Reopen when:** a sharded review approves a diff whose defect an unsharded read finds.
