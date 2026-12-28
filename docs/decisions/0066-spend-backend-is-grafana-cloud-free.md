# D0066 The spend dashboard stays on Grafana Cloud Free; a local stack is not the default; history lives in run records

- **Status:** Accepted, 2026-12-19 (the maintainer created the stack and set the secrets). Proposed 2026-11-30. Amends D0034 (backend).
- **Decision:**
  - Grafana Cloud Free stays the backend for the OpenTelemetry spend dashboard. It is a permanent plan: the 14-day trial sends unlimited data, then the stack moves to Free and the limits apply (S64).
  - A self-hosted `grafana/otel-lgtm` container is not the default. It is the fallback if the Free limits bind.
  - Free retention is 14 days, so spend trends older than that come from the run records (`scripts/run-record.sh collect | digest`), not from Grafana.
- **Why:**
  - **The trial is not the plan.** Grafana's documentation says trial usage is never billed and the account then moves to the Free plan, with no card to start (S64). Justin's reading holds: unlimited during the trial, limits after.
  - **A local stack cannot be reached from a runner.** Telemetry leaves GitHub-hosted runners, so `localhost` is not an endpoint. Two ways in, both with a cost:
    - A tunnel to the laptop: the stack must be up for every run, a hostname is a new secret, and a run whose export fails loses that data. The tunnel vendor's terms were not read (the docs host is blocked from the cloud environment).
    - A buffer: the collector's file exporter writes newline-delimited OTLP JSON in CI and the OTLP JSON file receiver reads it back locally. Round trip works for uncompressed JSON only; both components are alpha and the exporter does not fsync or retry (S66, S67). The file then has to leave the runner, as an artifact (public on a public repository, and artifacts are not secret-masked) or a committed file.
  - **The stack is a dev tool.** Its README says it is intended for development, demo and testing, data is lost unless `/data` is mounted, and retention is set per component by flags (S65).
  - **Effort.** Cloud Free is two secrets; the local route is a tunnel or a replay job plus a container to keep running.
  - **Short retention is acceptable.** The records already hold per-issue, per-model token counts and Actions keeps their logs; Grafana adds live per-step and tool detail where 14 days is enough.
- **Evidence:** the vendor documents above; no export has run yet (moho #1097 is merged and waits on the OTLP secrets).
- **Sources:** S64, S65, S66, S67.
- **Reopen when:** the pilot exceeds a Free limit, or Justin wants history beyond 14 days in Grafana (then the replay route or a paid plan is weighed).
