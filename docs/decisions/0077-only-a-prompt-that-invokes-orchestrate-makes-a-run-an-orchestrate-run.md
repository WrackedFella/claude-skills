# D0077 Only a prompt that invokes orchestrate makes a run an orchestrate run

- **Status:** Accepted, 2026-12-01.
- **Decision:** `step-check` treats a run as an orchestrate run only when a user text message starts `/devflow:orchestrate` (or its command tags) or the run calls the orchestrate Skill. Tool results and a skill body that mention `devflow:orchestrate` do not count. `pr-review` runs one plain command per Bash call.
- **Why:**
  - **The behaviour.** Every headless `pr-review` run ended with orchestrate's "Paused: run ended without a pull request" comment and the `agent-paused` label, after its review had posted. `pr-review.yml` refuses to merge a labelled PR, so approved PRs #1318 and #1329 were held.
  - **Cause.** The Stop hook (D0002, D0056) decided "orchestrate run" by searching all user messages, tool results included, for `devflow:orchestrate`. `pr-review`'s own text (it resolves `Standards` as orchestrate does) matched, so the hook demanded orchestrate's steps and paused the PR.
  - **Same class as D0076's eval finding.** A hook written for one mode fires in another; the fix scopes the hook to the mode, not the other mode to the hook.
  - **Separate cause of the PR #1329 review's one denial.** `cd /tmp && …/pr-facts 1329 …; echo exit=$?` was denied because `echo` is not allowed; `pr-facts` itself matched the allow-list.
- **Evidence:** S76; `tests/step-check.test.sh` (a `pr-review` transcript is exit 3 and the hook makes no `gh` call).
- **Proof:** the next `pr-review` run on an agent PR posts its review with no `Paused:` comment and no `agent-paused` label.
- **Reopen when:** an orchestrate run is missed by the narrower match (a run with no `step-check:` pause where one was due).
