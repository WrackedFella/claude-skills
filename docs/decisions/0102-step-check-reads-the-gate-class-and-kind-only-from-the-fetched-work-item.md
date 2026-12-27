# D0102 `step-check` reads the gate class and kind only from the fetched work item

- **Status:** Accepted, 2026-12-27 (hotfix: live runs checked as the wrong kind of item). Fixes the reading D0091 intended.
- **Decision:** the gate class and `kind` come only from the output of the run's first fetch of its own item (`gh issue view <n>`, `gh api .../issues/<n>`, `az boards work-item show --id <n>`, returning the body). Prompts, skill text and other tool results are not read. The hook's stop note names both (`gate=`, `kind=`). The hook also leaves unpaused an item closed as completed, or one whose head has a merged PR with `Closes #<n>`, as moho #1629 does in the workflow.
- **Why:** the orchestrate skill's text reaches the transcript as a user message and quotes `<!-- board: gate=glue; eligible=yes; kind=refactor -->`; the first match won, so feature and fix runs were required to make a refactor builder call and owed no tests, test review, implementation or challenge.
- **Evidence:** S103; `tests/step-check.test.sh` (skill text ahead of a domain item, fetches of other items, each fetch form).
- **Sources:** S103; D0091.
- **Limits:** an item read by a command outside those forms leaves the gate class unknown (no test-review requirement) and the kind standard (TDD steps required). A run resumed from an existing branch still owes the steps its earlier run made.
- **Reopen when:** a stop note shows `gate=unknown`, or a resumed run is blocked for steps its branch history already shows.
- **Port:** the .NET fork needs the `step-check` change.
