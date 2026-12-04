# D0075 A scoped test loop and ranged reads in the builder are queued for a standard-tier run after the freeze

- **Status:** Proposed, 2026-12-01.
- **Decision:** Two per-crate scoping changes are written up and queued, not built, until the eval freeze lifts and D0073 step 1 is done.
  - **Scoped loop:** the builder runs the tests of the touched packages during red-green, challenge and refactor (`just test -E 'package(<crate>)'`, already the repository's per-crate command) and runs the full `just check` once before handing back. Whether a repository's skill text already says so is checked first; moho's `CLAUDE.md` documents the command.
  - **Ranged reads:** for files over a size threshold the builder reads the function and its tests, not the file (D0036).
  - **Risk to hold:** a scoped loop can pass while a dependent crate fails; the full gate before hand-back and CI remain the catch, so pass rate is the metric, not gate-fail count.
- **Why:**
  - Builder `Read` is 56% and `Bash` 42% of its 8.42 MB of tool results over 49 runs; reads are the bulk, and `Bash` time sets the gaps that D0073 suspects.
  - Run cost tracks builder call count (correlation about +0.93 over 51 runs) more than edited files (+0.66): fewer, shorter turns are what lowers cost.
  - Changed lines are not in the run record, so size effects cannot be refined; adding `changed_lines` to the record (no model call) is part of this item.
- **Expected saving:** a share of the 5-8% D0035 estimates for early output cuts, plus up to the 8.9% bound of D0073 if gaps are the cause; they overlap and are not added.
- **Quality risk:** low-medium (a scoped loop hides cross-crate breaks until the final gate).
- **Proof:** standard tier on pause-free domain cards; keep if Sonnet cache-read median falls 15% and passes and defect rejects do not drop by more than one (D0008, D0011). Evals use the staged modes of D0070 (an `intake_only` or reviewer-only replay for changes to those steps) so the run is the cheapest that answers.
- **Sources:** S74.
- **Reopen when:** D0073 step 1 shows misses are expiries unrelated to loop length, or a change to the builder prompt lands first and moves the baseline.
