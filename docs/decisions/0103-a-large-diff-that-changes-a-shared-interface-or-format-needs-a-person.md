# D0103 A large diff that changes a shared interface or a persisted format needs a person

- **Status:** Accepted, 2026-12-27.
- **Decision:** `pr-verdict` takes a fourth judgment flag, `--shared-change`: the diff changes or removes a public item that code outside its own component uses, or changes a persisted or wire format, whether or not the spec names it. It sets `Sign-off: human` only when `pr-facts` reports `over_size_limit` (more than `SIZE_LIMIT` source lines); a facts file without the field counts as over.
- **Why:** sharded review and the light-tier CI waiver remove the size trigger, so a large diff can merge with no person. `--undeclared-api` skips a change the spec names, and these changes are the costliest to correct after merge. The user asked for it.
- **Evidence:** of the six sharded-replay rejections checked on 2026-12-27, three named real small defects or test gaps (S104), so some findings are expected to reach the base branch after a sharded approve.
- **Sources:** S104; D0094.
- **Limits:** the flag is a reading by the reviewing model, not a path or symbol check; a change it misses merges as before. Under the limit nothing changes.
- **Reopen when:** a large interface or format change merges with `Sign-off: agent`, or the flag stops changes the user would not have looked at.
- **Port:** the .NET fork needs the `pr-verdict`, `pr-facts` and `pr-review` changes.
