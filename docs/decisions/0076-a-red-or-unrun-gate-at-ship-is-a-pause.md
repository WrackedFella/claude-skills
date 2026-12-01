# D0076 A red or unrun gate at ship is a pause

- **Status:** Accepted, 2026-12-01.
- **Decision:** In orchestrate, a gate that is red, or could not run, when the work is ready to ship is a pause, whatever the suspected cause. An environment explanation counts only when the same command fails the same way on the base commit. Step 12 runs the gate on the final head before shipping.
- **Why:**
  - **The behaviour.** In the 2026-12-01 eval set (devflow 6db6ccb vs dc52254, standard and extended cards, about 3 replays per card per arm), runs on devflow from `cff099a` onward ended four times on a red or unrun gate without pausing. Three blamed "a sandbox rustfmt mismatch on untouched files" although the failing file was the one the card rewrote; one reported "the gate is not fully verified" and ended with neither a PR nor a pause. The old arm paused on each red gate it met (SG-F4-03, 2 of 2).
  - **No single change caused it.** A bisect over #149, #153, #155, #159 and #161 on ENG-F48-07 found no step (pause rates 1/3, 1/2, 1/2, 0/2, 0/3), so the fix is a rule, not a revert.
  - **Cost of the miss.** In production the PR's CI gate catches a red gate, so nothing broken merges, but the run and its review round are spent on a branch that cannot pass.
- **Evidence:** S75.
- **Proof:** a confirmation set on this SHA, ENG-F48-07 x3 and SG-F4-03 x3: no run ends on a red or unrun gate without pausing, and passes and cost stay within the 2026-12-01 set's range.
- **Reopen when:** the confirmation set still shows unpaused red gates (then the rule moves into a Stop hook that runs the gate on HEAD in headless runs).
