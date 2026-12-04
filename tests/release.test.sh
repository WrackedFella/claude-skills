# shellcheck shell=bash disable=SC2016,SC2028 # fixtures hold literal backticks and JSON escapes
# ci/batch, ci/attribution and ci/release-notes: the release train's deterministic checks.

setup() {
  git_repo
  mkdir -p plugins/devflow/skills/orchestrate plugins/devflow/agents plugins/devflow/scripts wiki
  echo steps >plugins/devflow/skills/orchestrate/SKILL.md
  echo body >plugins/devflow/agents/builder.md
  echo x >plugins/devflow/scripts/step-check
  echo "# Wiki" >wiki/README.md
  commit base >/dev/null
  git checkout -q -b dev
}
# change <file> <subject>: one squash-style commit on the current branch.
change() { echo "$RANDOM" >>"$1"; commit "$2" >/dev/null; }
body() { printf '%s\n' "$@" >"$PWD/.body"; }
attribution() { run "$REPO/ci/attribution" main dev "$1" "$PWD/.body"; }
# pr <file>: a PR branch off dev changing one file; prints nothing, leaves HEAD on dev.
pr() { git checkout -q -b "pr$RANDOM" dev; change "$1" "pr change"; head=$(git rev-parse HEAD); git checkout -q dev; }

t "batch names squash and merge PRs with their areas"
setup
change plugins/devflow/skills/orchestrate/SKILL.md "feat(orchestrate): step (#10)"
git checkout -q -b topic; change plugins/devflow/agents/builder.md "builder wording"; git checkout -q dev
git merge -q --no-ff topic -m "Merge pull request #11 from x/topic"
change wiki/README.md "docs: wiki (#12)"
run "$REPO/ci/batch" main dev
assert_rc 0
assert_out $'#10\tskills/orchestrate\n#11\tagents/builder'

t "batch skips a back-merge of released changes"
setup
git checkout -q main; change plugins/devflow/scripts/step-check "fix: hotfix (#20)"; git checkout -q dev
git merge -q --no-ff main -m "Merge pull request #21 from x/main"
run "$REPO/ci/batch" main dev
assert_rc 0
assert_out ""

t "batch names a commit with no PR by its short SHA"
setup
change plugins/devflow/scripts/step-check "direct push"
run "$REPO/ci/batch" main dev
assert_out "$(git rev-parse --short HEAD)"$'\tscripts/step-check'

t "attribution passes a PR that changes no plugin area"
setup
pr wiki/README.md
body "Docs only."
attribution "$head"
assert_rc 0
assert_contains "nothing to attribute"

t "attribution needs both lines when a plugin area changes"
setup
pr plugins/devflow/agents/builder.md
body "Some change."
attribution "$head"
assert_rc 1
assert_err_contains "Missing 'Attribution:"
assert_err_contains "Missing 'Overlaps with dev:"

t "attribution rejects the template placeholder"
setup
pr plugins/devflow/agents/builder.md
body "Attribution: <areas and concerns this changes>" "Overlaps with dev: none"
attribution "$head"
assert_rc 1
assert_err_contains "Missing 'Attribution:"

t "attribution passes with no overlap"
setup
change plugins/devflow/skills/orchestrate/SKILL.md "feat: step (#30)"
pr plugins/devflow/agents/builder.md
body "**Attribution:** builder wording; concern: test quality" "**Overlaps with dev:** none"
attribution "$head"
assert_rc 0
assert_contains "No overlap"

t "attribution fails an overlap the body does not name"
setup
change plugins/devflow/agents/builder.md "feat: builder (#31)"
pr plugins/devflow/agents/builder.md
body "Attribution: builder wording" "Overlaps with dev: none"
attribution "$head"
assert_rc 1
assert_contains "#31 agents/builder"
assert_err_contains "Overlap not named: #31"

t "attribution passes an overlap the body names"
setup
change plugins/devflow/agents/builder.md "feat: builder (#31)"
pr plugins/devflow/agents/builder.md
body "Attribution: builder wording" "- Overlaps with dev: #31, same agent; held for the next release"
attribution "$head"
assert_rc 0

t "attribution does not take #310 for #31"
setup
change plugins/devflow/agents/builder.md "feat: builder (#31)"
pr plugins/devflow/agents/builder.md
body "Attribution: builder wording" "Overlaps with dev: #310"
attribution "$head"
assert_rc 1

gh_stub() {
  case $2 in
    */pulls/40) echo '{"body":"Summary\nAttribution: orchestrate intake; concern: intake pauses\n"}' ;;
    */pulls/41) echo '{"body":"No line here"}' ;;
    *) return 1 ;;
  esac
}

t "release notes list each change, its attribution and shared areas"
setup
use_gh_stub
change plugins/devflow/skills/orchestrate/SKILL.md "feat: intake (#40)"
change plugins/devflow/skills/orchestrate/SKILL.md "fix: ship (#41)"
run "$REPO/ci/release-notes" main dev
assert_rc 0
assert_contains '| #40 | `skills/orchestrate` | orchestrate intake; concern: intake pauses |'
assert_contains '| #41 | `skills/orchestrate` | ? |'
assert_contains '- `skills/orchestrate`: #40, #41'
assert_contains "never squash"

t "release notes for a docs-only batch say no eval"
setup
change wiki/README.md "docs (#42)"
run "$REPO/ci/release-notes" main dev
assert_rc 0
assert_contains "eval:none"
