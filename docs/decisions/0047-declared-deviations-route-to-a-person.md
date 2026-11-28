# D0047 A blocker on a declared deviation routes to a person; the fix loop never applies it

- **Status:** Proposed, 2026-11-28.
- **Decision:** `pr-review` reads the PR body's `**Deviations:**` entries after the finders have run. A blocker on a declared deviation is `fix: needs-decision`, so `pr-verdict` gives `Route: human`. Every declared deviation gets one line in the review's `Deviations` section. A declaration never refutes a finding or waives a rule, and finders and the refuter stay blind to PR text (the review is blind to PR text by design).
- **Why:**
  - **Observed.** moho #1143 (ENG-F18-23): the builder declared `GridCell` is `Clone`, not `Copy`, because sibling #936 adds a `String` field. The reviewer judged the spec text only, raised B6 (X1) as auto-fixable, and the fix loop added `Copy` in bd91bff, the change the declaration argued against.
  - **The loop cannot judge it.** Whether the spec or the deviation is right is a plan decision, which `Route: human` already means (D0020, `needs-decision`).
  - **Safe direction.** The declaration is author-written text. Using it only to route to a person, never to dismiss, keeps a builder from talking a blocker away.
- **Evidence:** moho #1143 reviews of 2026-11-28 (round 1 `Route: fix`, X1 B6) and its PR body (Deviations and readings); Engine relay of 2026-11-28 (run-1143 notes, not in a repository).
- **Reopen when:** declared deviations on routed PRs are accepted by the person in most cases (the route costs more than it saves), or a PR shows a declaration used to hide a real defect.
