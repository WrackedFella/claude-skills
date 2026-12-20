# shellcheck shell=bash
# ci/plugin-eval-covers: whether a change touches what the unit suite exercises.

setup() {
  git_repo
  mkdir -p plugins/devflow/skills/refine plugins/devflow/skills/orchestrate plugins/devflow/agents wiki
  echo a >plugins/devflow/skills/refine/SKILL.md
  echo a >plugins/devflow/skills/orchestrate/SKILL.md
  echo a >plugins/devflow/agents/builder.md
  echo a >wiki/README.md
  base=$(commit base)
}
covers() { run "$REPO/ci/plugin-eval-covers" "$base" "$(commit change)"; }

t "a covered skill runs the suite"
setup
echo more >>plugins/devflow/skills/refine/SKILL.md
covers
assert_rc 0
assert_out yes

t "a skill the suite never loads does not"
setup
echo more >>plugins/devflow/skills/orchestrate/SKILL.md
covers
assert_out no

t "an agent and the wiki do not"
setup
echo more >>plugins/devflow/agents/builder.md
echo more >>wiki/README.md
covers
assert_out no

t "one covered file among others runs the suite"
setup
echo more >>wiki/README.md
echo more >>plugins/devflow/skills/refine/SKILL.md
covers
assert_out yes

t "a bad base is a usage error"
setup
run "$REPO/ci/plugin-eval-covers" nope HEAD
assert_rc 2
