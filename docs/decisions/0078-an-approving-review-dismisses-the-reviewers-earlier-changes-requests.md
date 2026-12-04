# D0078 An approving review dismisses the reviewer's earlier changes requests

- **Status:** Accepted, 2026-12-01.
- **Decision:** `pr-post`, after posting a review whose body says `Verdict: approve`, dismisses the poster's own earlier `CHANGES_REQUESTED` reviews on the PR. Other authors' reviews are untouched. Best effort.
- **Why:**
  - **The behaviour.** A round-2 approve left the round-1 request-changes review in force (moho #1330; runs 1081, 1233), and a standing changes request blocks the merge (D0017's eligibility rules count one).
  - **Why dismiss.** Round 2 already confirmed each earlier blocker `FIXED` through the refuter (pr-review §2), so the earlier request is resolved by the reviewer's own finding.
  - **Why `pr-post`.** It already posts with the fresh App token and knows the poster's login from the response (D0061).
- **Evidence:** S76; `tests/pr-post.test.sh` (dismisses own, leaves a person's and an approval alone).
- **Proof:** a PR that goes reject then approve shows the first review as dismissed and becomes merge-eligible with no manual step.
- **Reopen when:** the App token lacks permission to dismiss (the script prints `could not dismiss`); then the workflow dismisses instead.
