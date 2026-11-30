# D0057 The chain's run cap counts items that occupy a run, and free slots go to the highest priority

- **Status:** Accepted, 2026-11-30 (Justin relayed the Engine project's feedback as the ask; refines D0030's cap, keeps its default of 1).
- **Decision:**
  - **Slots:** `AGENT_MAX_RUNS` counts one slot per work item with a `claude.yml` run queued or in progress, plus eval runs. A run of an item labelled `agent-paused`, or one with an open PR into `dev` whose body says `Closes #<n>`, holds no slot: it waits for a person or only hands over to PR review. A run waiting out the usage limit with no PR still counts (D0030).
  - **Order:** free slots go by the card header's `priority` (`P0` first, a card without one last), then issue number, instead of issue number alone.
  - `claude.yml` is named `Claude #<issue>` (`run-name`) so the advancer can tie a run to its item; an unnamed run counts as one slot, as before.
- **Why:**
  - **A slot should mean usage in flight.** D0030 bounds runs because the 5-hour usage window binds; a paused or PR-open item is not drawing on it, so counting it only idles the queue.
  - **Priority is already on the card.** `priority=P<n>` is written into the board header by the Tech Lead and read by the same script; issue number orders by creation, not importance.
- **Evidence:** Engine project feedback, 2026-11-30 ("cards that already have a PR open, or are paused, take up slots, and the queue starts cards by issue number rather than priority"). Not measured: how often a PR-open run was still running; the exclusion assumes the run is only in its PR-review hand-off.
- **Sources:** S27 (D0030).
- **Reopen when:** a run with an open PR is seen drawing on the usage window (fix rounds in the same run), or run records show the cap exceeded in practice.
