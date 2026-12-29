# D0117 A workflow mentions the owner when an item starts waiting for them

- **Status:** Accepted, 2026-12-29 (moho; approved by the owner).
- **Decision:** moho's `ask-owner.yml` comments `@<owner>` on each open issue or PR that newly carries `agent-paused`, `needs-human` or `awaiting-sign-off`, and again when a later review routes it to a person. It runs after the workflows that raise questions and calls no model. GitHub delivers the mention as a notification, so no secret or service is added.
- **Why:** rejects that needed a person merged in a median 15 hours, against 77 minutes when an agent fixed them (S109). Questions were posted by bots as labels and comments that mentioned and assigned no one, and a label alone notifies nobody.
- **Alternatives:** a mention written at each place that raises a question was rejected: they are spread over devflow scripts, skill prose and moho workflows, and a new one would be silent. A workflow on `issues: labeled` was rejected: labels added with `GITHUB_TOKEN` start no workflow (S108). Assigning the item was rejected: an assignment that stays in place sends nothing for a second question. A chat or SMS service was rejected: it needs a secret and an account.
- **Limits:** the notification reaches a phone only with GitHub Mobile and its push setting on (S110). A question raised in a cloud thread under the owner's account is left to the thread. A sleeping owner still answers in the morning.
- **Reopen when:** mentions go unseen, or the wait for an answer does not fall.
