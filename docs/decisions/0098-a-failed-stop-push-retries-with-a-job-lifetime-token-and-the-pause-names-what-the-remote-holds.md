# D0098 A failed stop push retries with a job-lifetime token, and the pause says what the remote holds

- **Status:** Accepted, 2026-12-22 (Engine relay on moho #1457 and #781). Amends D0097.
- **Decision:**
  - `step-check --hook` retries a failed work-branch push with `DEVFLOW_RESCUE_TOKEN`, when set (header `x-access-token`, replacing the one the action wrote), and runs the pause calls (`gh pr list`, label, comment) with it as `GH_TOKEN`. Unset, behavior is unchanged.
  - The pause comment states the work branch's pushed commit, or that the push failed and how many commits exist only on the runner. It no longer says the branch "holds everything pushed so far".
  - A consumer sets `DEVFLOW_RESCUE_TOKEN` to the job's own token (`github.token`), which lives as long as the job; the action's app token lives one hour.
- **Why:** moho runs 50884344151 (#1457, 122 min) and 50868661604 (#781, 67 min) ended `success` with steps missing and no PR; their commits were lost. Both lasted over an hour, so the hook's push and pause (made with the action's app token) failed, as in #1275 (D0097). The consumer's post-run push also failed (`could not read Password`): the action restores `.git/config` after the session, dropping the checkout's credential header, and revokes its token. Two causes, two pushes: expiry broke the in-session pushes, the restore broke the post-run one. Both runs predate D0097 (devflow df02cad).
- **Not done:** a push after every orchestrate step. With a live token the stop-time push already saves everything; without one a per-step push fails too, and a skill rule is prose, not a gate.
- **Evidence:** S99; `tests/step-check.test.sh` (pause note for a pushed and a failed push, rescue token used for the pause calls).
- **Sources:** S99; S98; D0097; D0059.
- **Reopen when:** a run under one hour still loses commits, or the job token cannot push the work branch (ruleset).
- **Port:** the .NET fork needs the same `step-check` change.
