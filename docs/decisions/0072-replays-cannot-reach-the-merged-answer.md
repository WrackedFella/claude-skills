# D0072 Replays cannot reach the merged answer, and a replay that did is flagged

- **Status:** Accepted, 2026-11-30 (Justin merged moho #1321 and #1322).
- **Decision:**
  - A replay's checkout holds only the history of its base. Every other ref and object is deleted, and the job fails if the reference commit is still reachable.
  - The agent may not fetch, pull, `ls-remote` or use the web, and its `gh api` is limited to issue endpoints.
  - Score fetches what it needs after the replay. It records `exposure` (the markers found) when the replay's commands touched a `dev` ref or a fetch, or its log names the reference SHA or the merged PR. The report counts exposed replays.
  - The base is the start commit's code with the default branch's workflows, so a swept `eval-base/` branch can be rebuilt with the job token. Concurrent replays of a card share it.
- **Why:**
  - **The answer was reachable.** Replays checked out every branch, so `dev`, which holds the reference fix, and other replays' branches were in reach. `gh api:*` could read the merged PR.
  - **Leakage hides regressions.** If both arms can copy the answer, their scores converge and a regression can hide. Agents have read earlier trials' git history during evals (S1). Benchmark solutions that are reachable inflate scores (S72).
  - **Detection backs up blocking.** The repository is public, so blocking alone can't be complete; detection shows whether a replay reached the answer.
- **Evidence:** moho runs 46465434269 and 46465505704 failed at the `eval-base` push after the sweep (D0050). Run 46467197688 replayed ENG-F45-02 through intake on the fix with no denials, `exposure: false`. Sets before 2026-11-30 were exposed on both arms equally: their comparisons stand, but their absolute pass rates may be inflated.
- **Sources:** S1, S72.
- **Reopen when:** a replay is flagged exposed through a path the deny rules don't cover.
