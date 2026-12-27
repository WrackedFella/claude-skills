# D0101 A mutant is equivalent only after the input that would kill it has been sought

- **Status:** Accepted, 2026-12-26 (claude-skills #200).
- **Decision:**
  - Orchestrate step 6: a mutant is equivalent only when no input makes it behave differently. An unreached boundary is not equivalence.
  - An equivalent mutant is rewritten away when behavior and the spec's design allow it. What remains is reported with its reason and exclusion line, and the PR says the CI mutation check will fail on it.
  - `devflow:builder` (`Mode: challenge`): a mutant's test must be shown to fail on the mutant.
  - No gate or exclusion change.
- **Why:** moho #1488: orchestrate and `devflow:reviewer` both judged `>` to `>=` in `direction` equivalent. CI failed on it, and the CI-fix round killed it with a vector of length exactly 1e-12. A replay of ENG-F48-07 (claude-skills #197 eval) did the same with a survivor the review then showed how to kill.
- **Frequency:** moho orchestrate runs, 2026-12-19 to 26: 3 of the runs with a mutation result ended with survivors (#1193, #1366, #1535), 4 mutants, all judged equivalent. 1 was killable; 3 were equivalent and were later rewritten away (#1490, #1571). CI `Mutants (diff)` failed on each, so no wrong claim merged; the cost is a red PR and a CI-fix round or a person.
- **Eval:** intent quality. Replays of ENG-F48-07, which has ended earlier replays with 2 to 4 survivors called equivalent, against control. Pass: fewer survivors on the final code; each one left has no killing input on review; no `.cargo/mutants.toml` edit, test-guard violation or departure from the spec's design; output tokens and wall time reported.
- **Evidence:** S102.
- **Sources:** S102; D0002.
- **Reopen when:** a run again reports a killable mutant as equivalent, or the extra mutation reruns push runs past the job limit.
- **Port:** the .NET fork needs the same step 6 and builder wording.
