# D0068 Work progress is a scheduled JSON snapshot with a Pages view; it replaces D0067's views-first plan

- **Status:** Accepted, 2026-11-30; implemented by moho #1323, #1327; page live. Supersedes D0067 for the progress dashboard.
- **Decision:**
  - A scheduled Action (every 30 minutes, plus manual dispatch) builds `progress.json` (schema 1) from issues, labels, PRs, reviews, check runs and `Claude` workflow runs. The JSON is the product; the page is a view of it.
  - State is derived from labels, PRs and runs only (`needs-human`, `agent-paused`, a live `Claude #<n>` run, an open PR that closes the item, `agent-queued`, `agent-ready`, closed within 7 days). Board Status is not read: the Actions token cannot reach a user Project, and a PAT in a scheduled workflow is not worth the exposure (Justin chose this 2026-11-30).
  - The snapshot is force-pushed to an orphan `progress-data` branch (one commit, no history), so `dev` is not churned and any Claude session reads it with the contents API. The page is deployed with `actions/deploy-pages`.
  - No spend and no secrets appear in the snapshot or page; spend stays in Grafana (D0066).
  - Build and derivation live in moho `scripts/progress.sh`; the derivation is pure and tested against a fixture in `just check`.
- **Why:**
  - **Claude can read it.** Board views are not readable from cloud threads or Actions; a JSON file in the repo is. Justin wants to discuss the dashboard with a session (requirement, 2026-11-30).
  - **Replaces the ad-hoc status reports** with a page that opens without a session.
  - **Public by construction.** The inputs are already public on moho; excluding spend and board fields keeps it that way.
  - **A saved board view stays useful** for filtering by hand; this does not preclude one.
- **Cost:** a small script and workflow to maintain; data up to 30 minutes stale; the page is public.
- **Evidence:** moho PR for `progress.sh`, `progress.yml` and `site/progress`; token-scope reasoning from S63 (default `GITHUB_TOKEN` is per-job scoped); the unreadable-Project claim comes from the project's memory of Board sync, not a fresh test. Not verified: that Pages deploys from a `schedule` run on `dev` under the default `github-pages` environment rules.
- **Sources:** S63.
- **Reopen when:** the page needs board Status or priority (then weigh a read-only PAT), or run-level spend should join (then use run records, not Grafana scraping).
