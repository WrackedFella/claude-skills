# D0067 Work progress is shown by saved GitHub Project views first; a custom page is built only for what they cannot show

- **Status:** Superseded by D0068, 2026-11-30.
- **Decision:**
  - The progress dashboard is separate from the spend dashboard: different sources (board, issues, PRs, labels versus run telemetry), cadence and readers.
  - Step 1, no code: saved views on the existing board. A status board by `Status`; a table filtered to the pause and flag labels (`agent-paused`, `needs-human`); a view of open agent PRs; and the Project's Insights charts (burn-up, items by Status over time).
  - Step 2, only if a gap remains after a week of use: a scheduled Action builds a static page from `gh api` (issues, PRs, workflow runs) and the run-record digest. It is hosted on GitHub Pages; the data it shows is already public on moho, but spend figures are not, so they stay out of a public page (Grafana carries spend).
  - A Grafana GitHub data source is a combined-dashboard option to check later, not adopted.
- **Why:**
  - **Already paid for and already current.** The board is the record of item state; Project charts, current and historical, are reported as available on all plans (S68, to recheck). A saved view costs nothing to build or host and cannot drift from the board.
  - **Replaces the ad-hoc reports** Justin asks sessions for with a page that opens without a session.
  - **A custom page is code to maintain.** It earns its place only for what views cannot show (for example run-level pause reasons); the need is not yet shown.
  - **Pages exposure.** Pages from a public repository is public. Pages from a private repository needs a paid plan; this was not verified and is not relied on.
- **Evidence:** the Projects documentation (S68); label names from moho `claude.yml` and the board contract in memory. No view has been built.
- **Sources:** S68.
- **Reopen when:** a week of use leaves a question the views cannot answer, or pause reasons need to be read at a glance.
