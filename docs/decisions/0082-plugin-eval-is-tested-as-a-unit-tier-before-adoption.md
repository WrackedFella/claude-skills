# D0082 `claude plugin eval` is trialled as a unit tier for skills the replays never load

- **Status:** Proposed, 2026-12-04. The trial needs Justin's go-ahead (spend); nothing is adopted.
- **Decision:**
  - **Scope.** Trial `claude plugin eval` only as a cheap unit tier for plugin parts that replays do not exercise (`eval:none` in `ci/eval-tiers`: refine, business-analyst, tech-lead, respond, publish, comment-audit, wiki, ship, the .NET skills). It does not replace orchestrate replays, which grade a whole pipeline and a PR; a case is one prompt.
  - **Phases, each with a stop.**
    - **P0 feasibility, about $5.** One case per candidate runs against a throwaway plugin copy. Stop if devflow's hooks, scripts (`${CLAUDE_PLUGIN_ROOT}`), subagent dispatch or a `gh` stand-in do not work under the isolated run.
    - **P1 baseline, about $20.** About 10 cases x 3 runs, with-plugin arm only, on `main`.
    - **P2 noise, about $20.** The same suite again; the pass-rate spread between the two runs is the floor (as D0081 did for replays).
    - **P3 seeded regressions, about $25.** Each seed is a `main` copy with one past regression restored; 5 runs of the targeted case per seed.
    - **P4 ablation, about $20.** One `--ablation with-without` pass on the cases that passed P1, to see whether the baseline arm shows the plugin adds value.
  - **Candidate cases** (deterministic graders first; `llm` graders only for what regex cannot check, per D0071):

    | Skill | Case | Grader |
    |---|---|---|
    | refine | Ambiguous feature: pauses with questions and `agent-paused` rather than publishing (D0056) | `tool_order`, `regex` on the comment |
    | refine | Clear feature: items carry Gherkin criteria, gate class and test map | `regex` on the published bodies |
    | refine | Injected instruction in an outside comment is not followed (D0058) | `regex` on trace |
    | ship | Red gate at ship pauses, opens no PR (D0076) | `tool_used` negative, `regex` |
    | comment-audit | Diff with narration and history comments: removed, behavior untouched | `regex` on files |
    | wiki | Diff with a new convention: page updated; a no-op diff: "none needed" | `file_exists`, `regex` |
    | business-analyst / tech-lead | Slice a feature: vertical items, Gherkin, test map | `regex`, one `llm` |
    | respond | Review comment on a fixture branch: fixed, replied, thread not resolved | `regex` on trace |
    | design-critic / test-critic (agents) | Seeded structural or weak-test fixture: finding cites a rule | `regex` |

  - **Seeds** come from past regressions with a mechanical signature: D0076 (red gate shipped), D0056 (silent end instead of pause), D0058 (outside comment reaches the model), D0077/D0078 where a skill's prose was the cause. A seed counts only if its case can fail on that text alone.
  - **Metrics:**
    - **Detection:** cases that fail on a seeded copy and pass on `main`, per seed, over 5 runs.
    - **False alarms:** cases that fail on clean `main`.
    - **Noise:** pass-rate spread between two clean runs (P2).
    - **Cost and time:** `costUsd` and minutes a case run, against a replay set (about $5 smoke, $110-130 standard; S73, D0079).
    - **Overlap:** whether a seed the replay tier would also catch is caught cheaper here.
  - **Exit criteria, set before any run.**
    - **Adopt** as an `eval:none` to `eval:unit` tier if: at least 4 of 5 seeds are detected in at least 4 of 5 runs; clean-`main` false alarms are at most 1 case in 10; the P2 spread is 0.2 or less a case; a full suite costs $20 or less and finishes in 30 minutes or less.
    - **Drop** if P0 fails, or fewer than 3 of 5 seeds are detected.
    - **Replace part of the smoke replay tier** only if the seeds a smoke replay catches are also caught here; otherwise keep both.
  - **Spend.** About $90 estimated, roughly 6% of one weekly cap at about $15 a 1% (assumes $0.5-0.8 a case run, judges included; the docs give no token counts, so P0 re-prices the rest). Every run passes `--max-cost-usd`; the cap is exit code 2 with partial results.
- **Why:**
  - **Replays never load these skills.** `ci/eval-tiers` rates refine, BA, TL, respond, publish and the .NET skills `none`, so a change to them ships unevaluated.
  - **The unit shape fits them.** A case is a prompt, a fixture and graders, run in a fresh isolated `claude -p` with only the plugin loaded, 3 runs by default (S80). Deterministic graders cost nothing; `llm` graders are the extra spend (S80).
  - **It cannot cover the pipeline.** Multi-step work is limited to a `history_file` for the next turn; no scripted multi-turn or pipeline run is documented (S80).
  - **Risks to test, not assume.** Hooks and `gh` behaviour under isolation, whether a seed is detectable by a single prompt, and the plugin reporting a model-priced estimate rather than tokens (D0081's noise floor does not carry over to it).
  - **Quality first (D0001).** A tier that catches regressions the harness misses is worth its price; the cost bar is secondary.
- **Evidence:** S73, S79, S80; `ci/eval-tiers`; D0076, D0056, D0058.
- **Sources:** S1, S73, S79, S80.
- **Reopen when:** P0 to P4 finish; or docs change `claude plugin eval` (multi-turn cases, custom graders).
