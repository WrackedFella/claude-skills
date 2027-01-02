# D0126 Approved wording merges wherever and whenever it was approved

- **Status:** Accepted, 2027-01-02 (the maintainer; moho #1997). Amends D0110.
- **Decision:** a thread merges its own text PR into `dev` once the user has approved its wording, in any project thread or chat or on a decision card, before or after the PR opens. The user must have been shown the exact wording. The thread compares the diff with it; only links, numbers, dates, status and index lines, and typography may differ, and anything else goes back to the user. The comment on the PR links the approval and the wording and lists the differences. D0110's file exclusions and required checks stand.
- **Why:** D0110 asked for approval of the commit the user was shown. The user normally approves a draft before any commit exists, so threads asked for a second approval by merging.
- **Evidence:** S118. In the two drafts compared with their PRs (moho #1780, #1912), the design document wording matched apart from typography.
- **Sources:** S118; D0110.
- **Rejected:** approval of the content without its wording. It covers about 5 more of the 32, but agents build from these documents, so a misread agreement could reach code unseen.
- **Limits:** as in D0110, the comparison is the thread's own and no check can prove the approval. Approval cards that only describe a change still lead to a second question.
- **Reopen when:** a thread merges wording the user had not seen, or most text PRs still wait for a person's merge.
