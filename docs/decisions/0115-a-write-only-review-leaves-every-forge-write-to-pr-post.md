# D0115 A write-only review leaves every forge write to pr-post

- **Status:** Accepted, 2026-12-28. Extends D0061.
- **Decision:**
  - Under `--write-only`, `pr-review` writes nothing to the forge. The follow-ups to file and the review threads to resolve go into the review file (`followups`, `resolve`).
  - `scripts/pr-post` makes those writes with its own fresh token: follow-ups before the review posts, so the body carries their issue numbers, and thread resolves after it.
  - `pr-post` holds the follow-up rules: at most 3, labelled `follow-up`, never `agent-ready` or `agent-queued`, and a same-titled open follow-up gets a comment instead of a second issue.
- **Why:** D0061 moved only the review's post to a fresh token. The follow-ups and resolves stayed inside the model run, so a review past the token's hour filed nothing (S106). A longer-lived token for the model step is rejected: the job token carries `statuses: write`, and that step runs PR code, which could then report the review gate green. Giving the run the App key to mint tokens exposes the key to the same code.
- **Not covered:** reads made after the hour still fail (issue text, dedup). A dedup that cannot read falls back to `pr-post`'s same-title check.
- **Evidence:** `tests/pr-post.test.sh` (filing, dedup, labels, limit, resolve, stale head files nothing).
- **Sources:** S106; D0061.
- **Reopen when:** a review fails on a read made after the token expired, or `pr-post` files a duplicate the model's dedup would have caught.
