# D0109 Refactoring candidates are listed weekly and file nothing

- **Status:** Accepted, 2026-12-27 (moho #1683).
- **Decision:** the weekly run digest lists the five functions with the highest cognitive complexity multiplied by commits to their file in the last 90 days, among those scoring over 15. It opens no issue; a person decides what becomes a card. The job fails when it measures nothing.
- **Why:** complexity matters most where code keeps changing, and the floor keeps trivial functions in busy files off the list. Failing on zero measured files is the lesson of D0108's removed workflow.
- **Evidence:** a run on the branch measured 402 files and ranked the two functions already known to be worst (moho #1683).
- **Limits:** the analyzer's last release is from 2023; a renamed file restarts its commit count.
- **Reopen when:** the list goes unused, or the analyzer stops parsing current Rust.
