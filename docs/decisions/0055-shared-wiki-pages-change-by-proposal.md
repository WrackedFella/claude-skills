# D0055 A PR proposes changes to a shared wiki page; a scheduled run folds them in

- **Status:** Accepted, 2026-11-29 (Justin chose this variant).
- **Decision:** a project lists its shared wiki pages (pages many work items edit) in `CLAUDE.md` (`Wiki shared pages`). `/devflow:wiki` does not edit a listed page. It writes one proposal file per work item, `<docs>/_proposals/<ID>.md`, holding the target page, the section and the text to add or change, in the page's own style. A scheduled workflow folds every proposal into its target page in one PR and deletes the files it folded. Unlisted pages are edited in the PR as before.
- **Why:** each proposal is a new file, so two PRs never conflict on it; the shared page changes in one PR at a time. Wiki changes stay in the work item's PR for review (the proposal is the reviewed text), and the wiki is still the source of truth once folded.
- **Evidence:** 13 of the 28 `dev` merges into agent and thread PRs (2026-11-26 to 11-29) conflicted in `wiki/searchlight/architecture.md`, which 22 commits touched in 3 days (D0052).
- **Cost:** a listed page lags its code by up to one fold interval (moho: daily); a reader needing the latest reads `_proposals/`. The wiki index links the folder. The fold run is one model call per interval, none when the folder is empty.
- **Rejected:** per-feature wiki runs (a feature's wiki is missing until its last card); keeping per-card edits and resolving conflicts (the conflict, a resolve run, a CI run and a review each time).
- **Reopen when:** proposals pile up unfolded, or the fold PR itself conflicts or loses content.
