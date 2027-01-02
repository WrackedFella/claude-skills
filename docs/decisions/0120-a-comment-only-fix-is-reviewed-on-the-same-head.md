# D0120 A fix that needed only a work-item comment is reviewed on the same head

- **Status:** Accepted, 2027-01-02. Extends D0099.
- **Decision:** after a fix round that pushed no commit, the consuming repository's review workflow reviews the same head again when the fix run commented on the work item after the review and said `Declined` to nothing. The same condition lets a later start review that head while the PR has no `needs-human`. The refuter decides whether the blocker is closed; the round cap and the no-progress route apply. In mode `fixed` the refuter reads the work item's trusted comments.
- **Why:** on moho #1895 the only blocker asked for a deviation comment on the work item. The fix run wrote it, the loop saw no new commit and handed the PR to a person.
- **Cost:** a code blocker that a fix run neither fixes nor declines, while commenting on the work item, gets one more review of an unchanged head. A `Route: fix` reject from that review with no fewer blockers goes to a person.
- **Not done:** reviewing again after any successful fix run, which re-rolls a verdict when nothing was written; a marker the fix run writes for the workflow, one more thing a model can forget.
- **Evidence:** S113.
- **Sources:** S113; D0099; D0020.
- **Reopen when:** a re-review of an unchanged head approves a blocker whose change was never made.
