# D0055 The per-card wiki edit of one architecture page is the largest conflict source (open)

- **Status:** Proposed, 2026-11-29; needs Justin's choice.
- **Decision:** none yet. Options: (a) keep it; `conflicts.yml` resolves wiki conflicts; (b) `/devflow:wiki` writes a card's section into a per-card file that a feature's last card folds into the page; (c) `/devflow:wiki` runs once per feature, on the feature's closing card.
- **Why open:** 13 of the 28 `dev` merges conflicted in `wiki/searchlight/architecture.md` (22 commits touched it in 3 days), more than any source file. (b) and (c) change what the wiki says between cards; the wiki is the documentation source of truth (moho CLAUDE.md).
- **Evidence:** D0052.
- **Reopen when:** decided.
