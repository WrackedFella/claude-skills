# D0084 Anthropic built-ins and marketplace plugins are called or mined, and none replaces a gated devflow role

- **Status:** Accepted, 2026-12-27 (the maintainer). Proposed 2026-12-04.
- **Decision:** Every Anthropic component is placed by one rule: a devflow piece is replaced only by something that matches its gate (verdict, route, spec check, refuter, unattended loop) and passes the tier that piece belongs to. None does today. Verdicts:

  | Anthropic component | Verdict | Devflow piece | Reason |
  |---|---|---|---|
  | `/code-review` (and `/review`, `ultra`) | Call as a finder only, after grader calibration | `pr-review` defect-finder | No verdict, route or spec check (S85); the swap is a replay test (not run). Decided in the 2026-12-04 thread; ultra bills usage credits and needs claude.ai login (S86) |
  | `/simplify` | Keep calling | orchestrate refactor step | Already used in Actions |
  | `/security-review`, `security-guidance` | Skip | `security-critic` (D0062) | Diff-only, no checklist-row or exploit-path rule (S82, S91) |
  | `claude-security` plugin | May be run or called, never copied; inclusion open (D0114) | `security-critic` | Proprietary licence that allows use and forbids redistribution (S91) |
  | `/ship`, `/steward`, `/autofix-pr` | Skip | `ship`, `respond`, `ci-fix`, `conflicts` | In-session watch in a local CLI, "your own" PRs, no Actions form (S83) |
  | Claude Ship: Code Review, PR Steward, Approvals | Skip; watch Approvals | `pr-review` sign-off, D0016, D0017 | Team and Enterprise plans only; a second approval policy beside ours (S84) |
  | `/goal` | Skip | Stop-hook `step-check` (D0002) | A model judges completion; D0002 needs a deterministic check (S88) |
  | `/batch`, dynamic workflows | Watch | `orchestrate` | A script holds the plan, which would fix step compliance by construction, but D0006 found one context best and a rewrite needs a replay set (S89) |
  | `/run`, `/verify`, `/run-skill-generator` | Watch | `acceptance-reviewer` | Opt-in step not yet field-tested (#96); moho is a native wgpu app (S90) |
  | `/doctor prompt-audit`, `/skill-doctor` | Try once (D0085) | all prompts | Flags text written for older models; no code or gate to replace (S90) |
  | Advisor tool | Test (D0086) | orchestrator, builder | A cost and quality lever on D0003, not a role swap (S87) |
  | `pr-review-toolkit` agents | Mine (D0087) | `test-critic`, `design-critic`, comment-audit | Apache-2.0 rubrics, no verdict or refuter (S91) |
  | `feature-dev`, `commit-commands`, `code-simplifier`, `hookify`, `ralph-loop` | Skip | planning roles, `ship`, `/simplify` | Interactive flows that duplicate roles with Gherkin criteria, gate class and issue state; ralph-loop repeats one task until done, as `/goal` does (S91) |
  | `skill-creator`, `plugin-dev` | Skip | `claude plugin eval` (D0082) | The unit tier already measures skills; devflow's entry points do not auto-trigger (D0022) (S91, S92) |
  | `anthropics/skills` document and design skills | Skip | none | No overlap with a code workflow (S92) |
  | Agent SDK | Skip | none | Runs go through `claude-code-action`; the SDK adds a host to run for no gate (S82) |

- **Why a rule, not a case-by-case:**
  - **Quality first (D0001).** The only overlap that could raise quality is the bug-hunting half of review, and `pr-review` is the eval grader: changing it now invalidates the calibration queued 2026-12-04.
  - **Headless.** A skill a person types at a prompt is not a job step. `/ship`, `/steward` and `/goal` are in-session; ultrareview from a script needs `claude ultrareview`, since `claude -p '/code-review ultra'` exits before findings (S86).
  - **Licensing.** Calling a plugin the user installed copies nothing into this MIT repository. Copying text is allowed only from Apache-2.0 sources, with attribution; `claude-security` is not (S91).
  - **Evidence bar.** A replacement runs the replay tier of the piece it replaces (D0081: pass-rate gaps under 3 of 10 are noise). A prompt-only addition runs the unit tier (D0082, D0083) where its skill is covered.
- **Evidence:** 316 entries in `claude-plugins-official`, 41 of them Anthropic-authored (S91); the command reference lists the bundled skills above (S82). Skill and plugin text read 2026-12-04; none was run.
- **Sources:** S82, S83, S84, S85, S86, S87, S88, S89, S90, S91, S92.
- **Reopen when:** a component gains a verdict-and-route form that runs in Actions; a replay or unit set shows one beating the devflow piece it overlaps; or a licence changes.
