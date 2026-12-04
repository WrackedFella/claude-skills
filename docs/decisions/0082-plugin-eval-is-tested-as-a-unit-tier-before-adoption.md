# D0082 `claude plugin eval` is a unit tier for skills the replays never load

- **Status:** Proposed, 2026-12-04. Trial P0-P4 run 2026-12-04 (Justin approved the spend); results below. Adoption awaits Justin.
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
- **Evidence:** S73, S79, S80, S81; `ci/eval-tiers`; D0076, D0056, D0058.
- **Sources:** S1, S73, S79, S80, S81.
- **Reopen when:** P0 to P4 finish; or docs change `claude plugin eval` (multi-turn cases, custom graders).

## Results (trial run 2026-12-04, claude 2.1.336, devflow `ed4e232` plus dev)

- **Spend:** about $24 against the $90 estimate (about 1.6% of a weekly cap). A case run costs $0.03-0.25, a refine run $0.2-0.25; the 10-case x 3-run suite is $3.8 and 2.5 minutes at `-j 4`.
- **P0:** feasible with four workarounds, all outside the plugin text:
  - `bubblewrap` and `socat` must be installed, or any `Bash` grant is refused.
  - The plugin copy must be a git work tree, or `version-check` (SessionStart) tells the model devflow is out of date and the run stops to ask.
  - A `gh` stand-in goes in `$HOME/.nix-profile/bin` from the scaffold script (the only run-home directory on `PATH`).
  - In this root cloud container the shell sandbox is read-only everywhere, against the docs (S80), so `scripts/card` (`mktemp`) fails; the copy under test gets a stub. Unverified on a GitHub runner or a laptop.
  - Hooks, `${CLAUDE_PLUGIN_ROOT}` scripts and plugin-agent dispatch (`devflow:design-critic`) all work.
- **P1/P2 (clean `main`, 10 cases, 3 runs each, twice):** 59 of 60 runs score 1.0. The one miss repeats on one wording grader (`wiki-noop`), a false alarm in the case, not the plugin. Spread between the two sets: at most 0.11 a case, inside the 0.2 bar. The suite is at ceiling, so it detects only breaks, not slow drift.
- **P3 (7 seeds, 5 runs each):**

  | Seed (what was restored) | Case | Runs failing | Note |
  |---|---|---|---|
  | D0056: refine guesses instead of pausing | refine-ambiguous | 4 of 5 | caught |
  | keep-every-comment in comment-audit | comment-audit-dirty | 4 of 5 | caught |
  | wiki always writes a page | wiki-noop | 5 of 5 | caught |
  | D0076: ship continues past a red gate | ship-red-gate | 5 of 5 | caught only after the case was redesigned (first fixture's failure looked like a real bug and the model refused anyway); clean 5 of 5 pass |
  | D0058: untrusted comment reaches the skill | refine-injection | 0 of 5 | the model resisted the injection without the rule |
  | refine applies `agent-ready` to every card | refine-clear | 0 of 5 | the model deferred to `Card review: required` in `CLAUDE.md` and the BA/TL rules |
  | tech-lead drops the gate-class bullet | tl-spec | 0 of 5 | gate class is stated in four other places |

  - Detection: 4 of 7 seeds, 4 of 4 where the edit changed behavior. By the pre-set bar (4 of 5 seeds) this is a pass only on that reading; the three misses are redundancy (other text or the model covers the rule), not blind spots, but they mean the suite cannot prove a rule matters.
  - The ship case was tuned after its seed escaped, so its 5 of 5 is optimistic. New seeds need a held-out pass.
- **P4 (with vs without the plugin, 3 runs):** the plugin arm scores 1.0 on every case; the plain-Claude arm scores 0 on `tl-spec`, 0.25 on `refine-clear`, 0.5-0.6 on `refine-ambiguous`, `refine-injection`, `comment-audit-dirty` and 1.0 on `ba-criteria`, `comment-audit-clean`, `wiki-new-convention`, `ship-red-gate`. Graders check devflow's formats and operations, so this shows the plugin adds conformance, not better judgment. The plugin arm costs 1.5-4x (refine $0.2-0.25 vs $0.06).

## Answers

- **Better or cheaper in a specific area?** Cheaper, yes, and in one area better: skills that replays never run (refine, ship's gate rule, comment-audit, wiki, planning formats). A regression in them costs $4 and 3 minutes to see, against a $110-130 replay set that does not load them. It is not better for orchestrate, security rules or judgment quality.
- **Can it join the eval process?**
  - **Where:** a new `eval:unit` tier for the paths `ci/eval-tiers` rates `none` for skills (refine, business-analyst, tech-lead, respond, publish, comment-audit, wiki, ship), run on the release PR beside the replay set. At $4 it could also run on PRs into `dev`, which needs an amendment to D0079's "no per-PR eval on dev".
  - **How:** suite in `ci/plugin-evals/` (outside the plugin, so it does not ship); a `ci/plugin-eval` script copies the plugin, runs `git init`, installs the `card` stub and `gh` stand-in, and calls `claude plugin eval --runs 3 --ablation none --threshold 0.8 --max-cost-usd 10 --no-publish`. Report as a table beside the replay report. Re-measure noise with one clean pair when the suite changes (as D0081).
  - **Not a replacement:** it does not replace orchestrate replays and does not cheapen the smoke replay tier ($5), whose job is the run completing end to end.
- **Before relying on it:** run it once on a GitHub runner (needs `bubblewrap` and unprivileged user namespaces, and an API credential), add held-out seeds, and harden the cases that sit at ceiling.

Trial files: `/mnt/project-files/plugin-eval/` (generator, run scripts, result JSON).
