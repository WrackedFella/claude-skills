# D0108 New functions over 100 lines fail the gate; complexity scores do not gate

- **Status:** Accepted, 2026-12-27 (moho #1673, #1682, #1688).
- **Decision:**
  - Clippy's `too_many_lines` (limit 100) fails `just check`. Functions already over it carry `#[expect(clippy::too_many_lines, reason = "existing debt")]`, which warns once the function is short enough, so an exemption cannot go stale.
  - A further check in `just check` fails when exemptions outnumber the base branch's, or the limit is bypassed (moho #1688).
  - The Metrics workflow is removed.
  - Cyclomatic limits and Clippy's `cognitive_complexity` are not used as gates.
- **Why:**
  - Metrics skipped every file and still passed, so its clean result meant nothing.
  - A line limit is deterministic and already ships with the toolchain.
  - A cyclomatic limit flags flat `match` blocks that read fine. Clippy says `cognitive_complexity` does not measure what its name says.
- **Evidence:** all 7 sampled Metrics runs processed 0 files; 36 functions out of about 16,000 were over the limit when it was turned on (moho #1682).
- **Sources:** S105.
- **Limits:** moving an exemption, or removing one and adding another in the same change, passes the count.
- **Reopen when:** hard-to-follow functions keep landing under 100 lines. The next step considered is having the PR review judge changed functions by cognitive complexity.
