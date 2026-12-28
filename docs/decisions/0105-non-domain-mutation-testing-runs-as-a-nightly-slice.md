# D0105 Mutation testing outside the domain paths runs as a nightly slice

- **Status:** Accepted, 2026-12-27 (moho #1664).
- **Decision:** `Mutants (nightly)` replaces the weekly run: one of 48 slices of the code outside the domain-logic paths each night, so a full pass takes 48 nights. Pull requests still mutation-test their domain-path changes.
- **Why:** the weekly run never finished, so it reported nothing. A slice fits the job's time limit and fails or passes on its own.
- **Evidence:** all 9 scheduled weekly runs hit the 2 hour shard limit; a sample of 37 mutants took 23 minutes including an 8 minute baseline, about 95 minutes for a slice of about 200 against a 180 minute limit (moho #1664).
- **Reopen when:** a slice hits the time limit, or a defect ships in code whose slice was more than a few weeks away.
