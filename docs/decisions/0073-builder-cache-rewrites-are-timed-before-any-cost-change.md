# D0073 Builder cache rewrites are timed against tool gaps before any cost change is built

- **Status:** Proposed, 2026-12-01.
- **Decision:** The first structural cost lever is to find out whether the builder's mid-run cache writes are idle-gap expiries (avoidable) or new content (not). No devflow change is made until the gap analysis says which.
  - **Step 1 (no run, no model call):** for the 29 metered production runs with a builder miss, join each miss to the wall-clock gap before its call (Actions job log timestamps, or the execution log) and to the tool that preceded it. Classify: gap over 5 minutes (expiry), or result over 20k tokens (new content).
  - **Step 2, only if expiries dominate:** shorten what runs inside a builder turn (scoped test commands in the loop, the full `just check` once at ship, D0075) or keep the builder's work in turns shorter than the TTL. Prove at the standard tier on pause-free domain cards (D0011 cost rule: Sonnet cache-read median down 15%, passes and defect rejects not worse).
  - **Not proposed:** moving the builder into the main conversation (1-hour TTL, S38) to win the TTL. D0006 folded tests and implementation into one subagent context and that context is the quality gain; a main-conversation builder also grows the orchestrator context all steps read.
- **Why:**
  - **Where the cost is.** In 51 metered production records (2026-11-27 to 11-30; $200.90 fitted total), builder cache writes were 14.47M tokens, all 5-minute, and 8.37M of them (58%) were writes after the step's first call over 20k tokens. The orchestrator wrote 3.99M, all 1-hour, with one miss.
  - **What it could be worth.** A rewrite replaces a read: at the fitted Sonnet prices (write 1.25x, read 0.1x of $1.85 per M, S37) that is $2.125 per M more, so 8.37M is about $17.8, or 8.9% of the $200.90, as an upper bound. The meter's definition counts any write over 20k, so genuine new content (a large `Read`) is included; the true avoidable share is between 0 and 8.9%.
  - **Why it is plausible.** Builder tool results are 56% `Read` and 42% `Bash` by bytes, and a builder is resumed by `SendMessage` after the Opus test-critic, mutation or gate waits; any gap over five minutes re-writes its median 123k-token context (peak 345k), where a read costs a tenth (S38).
- **Evidence:** meter fields of 51 production `RUN-RECORD` lines (S74); builder 29 of 49 steps with a miss, median 40 calls, context peak median 123k, max 345k. Orchestrator and comment-audit, wiki, test-critic show no or one miss.
- **Proof:** step 1 needs none; step 2 is the standard tier above, queued after the eval freeze.
- **Sources:** S37, S38, S74.
- **Reopen when:** step 1 shows most misses are new content (then the lever is D0036's ranged reads), or a model or harness change gives subagents the 1-hour TTL.
