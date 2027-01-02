# D0121 A workflow starts the all-OS CI run that an unattended build asks for

- **Status:** Proposed, 2027-01-02 (moho PR #1903).
- **Decision:** the build may run `gh workflow run CI --ref <branch>`. moho's `gh` stand-in records the branch instead of sending the request, and a step after the run starts `ci.yml` with the job's token and comments the link. Only that workflow is started, never on a base branch.
- **Why:** orchestrate step 9 asks for the run on a platform-sensitive change, and the build was denied the command (S114). Allowing it is not enough: the build's `gh` uses the Claude app token, which has no Actions write (S115).
- **Alternatives:** handing the build the job's token was rejected: it could start or cancel any workflow. Pushing a CI-only branch was rejected: the app token expires after an hour, and builds run close to or past it.
- **Limits:** the run that asked never sees the result. A later push gets no all-OS run.
- **Reopen when:** a failed all-OS run sits unread, or the Claude app can be granted Actions write for one workflow.
