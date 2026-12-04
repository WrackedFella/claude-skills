# D0087 `pr-review-toolkit` rubrics are mined into `test-critic` first; the PR-review prompts wait

- **Status:** Proposed, 2026-12-04. `test-critic` step applied in the PR that adds this record (Justin, 2026-12-04); review roles wait.
- **Decision:**
  - **Mine, do not depend.** The plugin ships six agents: comment-analyzer, pr-test-analyzer, silent-failure-hunter, type-design-analyzer, code-reviewer and code-simplifier (S91). Devflow keeps its own agents and may adapt rubric wording from the Apache-2.0 text; no text was copied, so no attribution is carried.
  - **Order.**

    | Rubric | Target | Tier | When |
    |---|---|---|---|
    | pr-test-analyzer: behavioral over line coverage, critical gaps | `test-critic` (orchestrate side) | replay, domain cards | next release after the unit tier is green |
    | silent-failure-hunter: swallowed errors, fallbacks, missing logging | `defect-finder`, `engineering-standards` error rows | replay | after grader calibration |
    | type-design-analyzer: invariants, encapsulation scores | `design-critic` | replay | after grader calibration |
    | comment-analyzer: comment rot | `comment-audit` | unit (covered) | any release |

  - **Bar.** A rubric lands only if a replay or unit case shows a finding the current agent missed and the refuter confirms it. Scores out of 10 are not copied: findings cite a rule (D0062).
- **Why:** The overlap is real but partial: the toolkit has no verdict, route or refuter, so a finding it makes still needs our filter (D0084). Rubrics are the cheap part to reuse. `pr-review` prompts are the eval grader's, so they stay untouched until its calibration, while `test-critic` runs only before implementation.
- **Applied:** `test-critic` Gaps gain silent error paths and async behavior, and an order by consequence; the agent's existing rubric already covers behavioral over line coverage and implementation coupling. The 1-10 scores were not taken.
- **Evidence:** README read 2026-12-04; agent prompt bodies not read, so wording is unvetted until the implementing thread reads them.
- **Sources:** S91.
- **Reopen when:** grader calibration is done, or the toolkit gains a verdict form.
