# shellcheck shell=bash disable=SC2016,SC2089,SC2090 # fixtures hold literal $, backticks and JSON
# pr-facts: deterministic review facts, in dry-run (two commits) and PR mode.

export GITHUB_REPOSITORY=o/r ISSUE_BODY="" CHECKS='[]' PR_COMMENTS='[]' REVIEWS='[]' REQUESTED='[]'
setup() {
  git_repo
  git config uploadpack.allowAnySHA1InWant true
  printf '# Project\n- **Domain-logic paths:**\n  - `core/**`\n  - `rules/src/a.rs`\n' >CLAUDE.md
  mkdir -p core app
  echo a >app/x.txt
  base=$(commit base)
  git remote add origin "$PWD"
}
gh_stub() {
  case "$*" in
    "api repos/o/r/issues/7") jq -cn --arg b "$ISSUE_BODY" '{title:"[ENG-F1-02] Thing", body:$b}' ;;
    "api repos/o/r/pulls/9") jq -cn --arg h "$HEAD" --arg m "${MERGEABLE:-clean}" '{head:{sha:$h, ref:"feat/ENG-F1-02-thing"}, base:{ref:"main"},
        user:{login:"bot"}, draft:false, state:"open", labels:[], mergeable_state:$m,
        body:"Closes #7", created_at:"2026-01-01T00:00:00Z"}' ;;
    "api repos/o/r/compare/"*) jq -cn --arg b "$BASE" '{merge_base_commit:{sha:$b}}' ;;
    "api repos/o/r/commits/"*"/check-runs"*) jq -cn --argjson c "$CHECKS" '{check_runs:$c}' ;;
    "api repos/o/r/commits/"*"/status") jq -cn --argjson s "${STATUSES:-[]}" '{statuses:$s}' ;;
    "api repos/o/r/issues/9/comments"*) echo '[]' ;;
    "api repos/o/r/issues/7/comments"*) echo "${ISSUE_COMMENTS:-[]}" ;;
    "api repos/o/r/pulls/9/comments"*) echo "$PR_COMMENTS" ;;
    "api repos/o/r/pulls/9/reviews"*) echo "$REVIEWS" ;;
    "api repos/o/r/pulls/9/requested_reviewers") jq -cn --argjson r "$REQUESTED" '{users: ($r | map({login: .})), teams: []}' ;;
    "api repos/o/r/"*"comments"*) echo '[]' ;;
    "api repos/o/r/actions/runs/200"*) echo '{"workflow_id":55}' ;;
    "api repos/o/r/actions/workflows/55/runs"*) echo '{"workflow_runs":[{"id":100},{"id":200}]}' ;;
    "api graphql"*) echo '{"data":{"repository":{"issue":{"lastEditedAt":"2025-12-01T00:00:00Z"}}}}' ;;
    *) echo "unexpected gh $*"; return 1 ;;
  esac
}

t "a glue item with no domain paths is a light review"
setup
ISSUE_BODY='<!-- board: gate=glue; eligible=yes -->'
echo b >>app/x.txt
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_rc 0
assert_json '[.mode, .gate_class, .tier, .files, .changed_lines, .stop]' '["dry-run","glue","light",["app/x.txt"],1,null]'
assert_json .signoff_triggers '[]'

t "a glue item that touches a domain path is a full review"
setup
ISSUE_BODY='Gate class: glue'
echo b >core/y.rs
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.gate_class, .tier, .domain_hits]' '["glue","full",["core/y.rs"]]'

t "an item with no gate class is a full review"
setup
ISSUE_BODY='no header'
echo b >>app/x.txt
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.gate_class, .tier]' '["unknown","full"]'

t "config, dependency and Visual: changes are sign-off triggers"
setup
ISSUE_BODY=$'gate=glue\n- [ ] Visual: the menu fits @ 390x844'
mkdir -p .github && echo x >.github/ci.yml && echo x >Cargo.toml
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '.signoff_triggers | length' '3'
assert_contains "gate, CI or agent configuration changed: .github/ci.yml"
assert_contains "dependencies or licenses changed: Cargo.toml"
assert_contains "Visual: criteria"

t "lockfiles don't count toward changed lines"
setup
ISSUE_BODY='gate=glue'
seq 1 500 >Cargo.lock
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json .changed_lines '0'

t "a PR with failing CI stops with a reject routed to fix"
setup
ISSUE_BODY='gate=glue'
echo b >>app/x.txt
HEAD=$(commit change) BASE=$base CHECKS='[{"name":"test","status":"completed","conclusion":"failure","details_url":"u"}]'
export HEAD BASE CHECKS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_rc 0
assert_json '[.mode, .issue, .id_match, .ci.state, .stop.verdict, .stop.route]' '["pr",7,true,"failing","reject","fix"]'

t "a PR in conflict stops with a skip, which posts no review"
MERGEABLE=dirty
export MERGEABLE
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.conflict, .stop.verdict, .stop.route]' '[true,"skip",null]'
unset MERGEABLE

t "a PR with green CI has no stop"
CHECKS='[{"name":"test","status":"completed","conclusion":"success","details_url":"u"}]'
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci.state, .stop]' '["green",null]'

t "an earlier failed run of the review workflow on the head is not CI, but another workflow's failure is"
CHECKS='[{"name":"Review and fix","status":"completed","conclusion":"failure","details_url":"https://x/runs/100/job/1"},{"name":"Review and fix","status":"in_progress","conclusion":null,"details_url":"https://x/runs/200/job/2"},{"name":"test","status":"completed","conclusion":"success","details_url":"https://x/runs/300/job/3"}]'
use_gh_stub
GITHUB_RUN_ID=200 run "$SCRIPTS/pr-facts" 9
assert_json '[.ci.state, .ci.failing, .stop]' '["green",[],null]'
CHECKS='[{"name":"Review and fix","status":"completed","conclusion":"failure","details_url":"https://x/runs/100/job/1"},{"name":"test","status":"completed","conclusion":"failure","details_url":"https://x/runs/300/job/3"}]'
use_gh_stub
GITHUB_RUN_ID=200 run "$SCRIPTS/pr-facts" 9
assert_json '[.ci.state, .ci.failing]' '["failing",["test"]]'

t "the pending Review gate status is not CI, but another pending status is"
CHECKS='[{"name":"test","status":"completed","conclusion":"success","details_url":"u"}]'
export STATUSES='[{"context":"Review gate","state":"pending","target_url":"u"}]'
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci.state, .stop]' '["green",null]'
export STATUSES='[{"context":"Review gate","state":"pending","target_url":"u"},{"context":"deploy","state":"pending","target_url":"u"}]'
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci.state, .ci.pending, .stop.verdict]' '["pending",["deploy"],"wait"]'
unset STATUSES

t "a CI covers line binds a command to its passing check"
printf '# Project\n- **CI covers:** gate (`^Gate`), mutation (`^Mutants`)\n' >CLAUDE.md
git add CLAUDE.md && base=$(commit base2) && git remote set-url origin "$PWD"
echo c >>app/x.txt
HEAD=$(commit change2) BASE=$base
CHECKS='[{"name":"Gate (linux)","status":"completed","conclusion":"success","details_url":"u"},{"name":"Mutants (diff)","status":"completed","conclusion":"success","details_url":"u"}]'
export HEAD BASE CHECKS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci_covers.gate.state, .ci_covers.mutation.state]' '["passed","passed"]'

t "a covered command whose check is absent or not green is not passed"
CHECKS='[{"name":"Gate (linux)","status":"completed","conclusion":"success","details_url":"u"},{"name":"Gate (macos)","status":"completed","conclusion":"success","details_url":"u"},{"name":"Gate (windows)","status":"completed","conclusion":"skipped","details_url":"u"}]'
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci_covers.gate.state, .ci_covers.mutation.state]' '["failed","missing"]'

t "no CI covers setting leaves every command missing"
setup
ISSUE_BODY='gate=glue'
echo b >>app/x.txt
HEAD=$(commit change) BASE=$base CHECKS='[{"name":"Gate","status":"completed","conclusion":"success","details_url":"u"}]'
export HEAD BASE CHECKS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.ci_covers.gate.state, .ci_covers.mutation.state]' '["missing","missing"]'

t "advisory reviewers' top-level comments since the last review are candidates"
printf '# Project\n- **Advisory reviewers:** `copilot-pull-request-reviewer[bot]`, `Copilot`\n' >CLAUDE.md
git add CLAUDE.md && base=$(commit base3) && git remote set-url origin "$PWD"
echo d >>app/x.txt
HEAD=$(commit change3) BASE=$base CHECKS='[]'
PR_COMMENTS='[
  {"id":1,"user":{"login":"Copilot"},"path":"app/x.txt","line":2,"body":"off by one","created_at":"2026-01-01T00:05:00Z","in_reply_to_id":null},
  {"id":2,"user":{"login":"Copilot"},"path":"app/x.txt","line":null,"original_line":1,"body":"later","created_at":"2026-01-02T00:00:00Z","in_reply_to_id":null},
  {"id":3,"user":{"login":"Copilot"},"path":"app/x.txt","line":2,"body":"reply","created_at":"2026-01-02T00:00:00Z","in_reply_to_id":2},
  {"id":4,"user":{"login":"someone"},"path":"app/x.txt","line":2,"body":"nit","created_at":"2026-01-02T00:00:00Z","in_reply_to_id":null}]'
REVIEWS='[{"id":9,"user":{"login":"bot","type":"Bot"},"author_association":"NONE","commit_id":"x","submitted_at":"2026-01-01T12:00:00Z","body":"Verdict: reject\nRoute: fix\nRound: 1"}]'
REQUESTED='["Copilot"]'
export HEAD BASE CHECKS PR_COMMENTS REVIEWS REQUESTED
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_rc 0
assert_json '.advisory' '{"reviewers":["copilot-pull-request-reviewer[bot]","Copilot"],"pending":true,"comments":[{"id":2,"author":"Copilot","path":"app/x.txt","line":1,"body":"later"}]}'

t "no Advisory reviewers setting yields no candidates"
setup
ISSUE_BODY='gate=glue'
echo b >>app/x.txt
HEAD=$(commit change) BASE=$base REVIEWS='[]'
export HEAD BASE REVIEWS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '.advisory' '{"reviewers":[],"pending":false,"comments":[]}'
PR_COMMENTS='[]' REQUESTED='[]'
export PR_COMMENTS REQUESTED

t "decisions are the Decision comments of trusted people, from the PR and its issue"
setup
ISSUE_BODY='gate=glue'
echo b >>app/x.txt
HEAD=$(commit change) BASE=$base REVIEWS='[]'
PR_COMMENTS='[
  {"id":1,"user":{"login":"owner","type":"User"},"author_association":"OWNER","created_at":"2026-01-03T00:00:00Z","html_url":"https://x/1","body":"**Decision:** keep it"},
  {"id":2,"user":{"login":"owner","type":"User"},"author_association":"OWNER","created_at":"2026-01-03T00:00:00Z","html_url":"https://x/2","body":"no decision yet"},
  {"id":3,"user":{"login":"b[bot]","type":"Bot"},"author_association":"NONE","created_at":"2026-01-03T00:00:00Z","html_url":"https://x/3","body":"Decision: from a bot"},
  {"id":4,"user":{"login":"stranger","type":"User"},"author_association":"NONE","created_at":"2026-01-03T00:00:00Z","html_url":"https://x/4","body":"Decision: from outside"}]'
ISSUE_COMMENTS='[{"id":5,"user":{"login":"mate","type":"User"},"author_association":"COLLABORATOR","created_at":"2026-01-02T00:00:00Z","html_url":"https://x/5","body":"Decision (mate): amend"}]'
export HEAD BASE REVIEWS PR_COMMENTS ISSUE_COMMENTS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.decisions[] | [.author, .url]]' '[["mate","https://x/5"],["owner","https://x/1"]]'
PR_COMMENTS='[]' ISSUE_COMMENTS='[]'
export PR_COMMENTS ISSUE_COMMENTS

t "outside comments are listed by author, time and URL, never by body"
setup
ISSUE_BODY='gate=glue'
echo b >>app/x.txt
HEAD=$(commit change) BASE=$base REVIEWS='[]'
PR_COMMENTS='[
  {"id":1,"user":{"login":"owner","type":"User"},"author_association":"OWNER","created_at":"2026-01-01T00:00:00Z","html_url":"https://x/1","body":"ok"},
  {"id":2,"user":{"login":"stranger","type":"User"},"author_association":"NONE","created_at":"2026-01-02T00:00:00Z","html_url":"https://x/2","body":"download this zip"}]'
export HEAD BASE REVIEWS PR_COMMENTS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.outside_comments, .outside_refs]' '[1,[{"author":"stranger","at":"2026-01-02T00:00:00Z","url":"https://x/2"}]]'
PR_COMMENTS='[]'
export PR_COMMENTS


t "no PR and no range is a usage error"
run "$SCRIPTS/pr-facts"
assert_rc 1

t "test files do not count toward changed lines"
setup
ISSUE_BODY='gate=glue'
mkdir -p app/tests
seq 1 500 >app/tests/a.rs
seq 1 10 >app/b_test.rs
seq 1 5 >app/c.rs
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.changed_lines, .test_lines, .signoff_triggers]' '[5,510,[]]'
assert_json .over_size_limit 'false'

t "a large glue PR needs a person unless gate and mutation passed on the head"
setup
ISSUE_BODY='<!-- board: gate=glue; eligible=yes -->'
seq 1 1000 >app/big.rs
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '.signoff_triggers' '["1000 changed lines, over 400 excluding lockfiles and tests"]'
printf '# Project\n- **CI covers:** gate (`^Gate`), mutation (`^Mutants`)\n' >CLAUDE.md
git add CLAUDE.md && base=$(commit base2) && git remote set-url origin "$PWD"
seq 1001 2000 >app/big.rs
HEAD=$(commit change2) BASE=$base
CHECKS='[{"name":"Gate (linux)","status":"completed","conclusion":"success","details_url":"u"},{"name":"Mutants (diff)","status":"completed","conclusion":"success","details_url":"u"}]'
export HEAD BASE CHECKS
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '[.tier, .signoff_triggers, .over_size_limit]' '["light",[],true]'
seq 1 3500 >app/big2.rs
HEAD=$(commit change3) BASE=$base
export HEAD BASE
use_gh_stub
run "$SCRIPTS/pr-facts" 9
assert_json '.signoff_triggers | map(test("over 3000 excluding")) ' '[true]'

t "--out writes the JSON to the file and prints one summary line"
use_gh_stub
facts_file=$(mktemp)
run "$SCRIPTS/pr-facts" 9 --out "$facts_file"
assert_rc 0
assert_contains "pr-facts: wrote $facts_file (tier light, stop none)"
[[ $(jq -r .tier "$facts_file") == light ]] || _fail "file lacks the facts: $(cat "$facts_file")"

t "security_hits list config, auth names, Security paths and risky added lines"
setup
printf -- '- **Security paths:** `app/admin/**`\n' >>CLAUDE.md
base=$(commit settings)
ISSUE_BODY='gate=glue'
mkdir -p .github/workflows app/admin src
echo x >.github/workflows/ci.yml
echo x >app/session_store.rs
echo x >app/admin/panel.rs
printf 'fn f() {\n    unsafe { g() }\n}\n' >src/ffi.rs
printf 'let api_key = "abcd1234efgh";\n' >src/client.rs
echo 'fn plain() {}' >src/plain.rs
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_rc 0
assert_json '[.security_hits[] | .file]' '[".github/workflows/ci.yml","app/admin/panel.rs","app/session_store.rs","src/client.rs","src/ffi.rs"]'
assert_json '[.security_hits[] | .reason]' '["CI, container, infrastructure or environment configuration","Security paths","authentication, secrets or policy code by name","added inline credential","added unsafe code or FFI"]'

t "a plain change and a test file named after auth have no security_hits"
setup
ISSUE_BODY='gate=glue'
mkdir -p tests
echo b >>app/x.txt
echo 'fn t() {}' >tests/auth_test.rs
head=$(commit change)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json .security_hits '[]'

t "an append-only gate list that only gained lines raises no config trigger"
setup
ISSUE_BODY='gate=glue'
mkdir -p scripts
printf 'a.rs\n' >scripts/sim-math.txt
printf -- '- **Append-only paths:** `scripts/sim-math.txt`\n' >>CLAUDE.md
base=$(commit settings)
printf 'b.rs\n' >>scripts/sim-math.txt
head=$(commit add)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.signoff_triggers, .append_only_ok]' '[[],["scripts/sim-math.txt"]]'

t "a deletion from an append-only gate list, or another script, is still a config trigger"
setup
ISSUE_BODY='gate=glue'
mkdir -p scripts
printf 'a.rs\nb.rs\n' >scripts/sim-math.txt
printf -- '- **Append-only paths:** `scripts/sim-math.txt`\n' >>CLAUDE.md
base=$(commit settings)
printf 'a.rs\n' >scripts/sim-math.txt
head=$(commit drop)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '.signoff_triggers | length' '1'
assert_contains "configuration changed: scripts/sim-math.txt"
git checkout -q "$base"
printf 'a.rs\nb.rs\nc.rs\n' >scripts/sim-math.txt
echo x >scripts/other.sh
head=$(commit add-and-script)
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_contains "configuration changed: scripts/other.sh"
assert_json '.append_only_ok' '["scripts/sim-math.txt"]'

lock_pkg() { printf '[[package]]\nname = "%s"\nversion = "%s"\n' "$1" "$2"; [[ -z ${3:-} ]] || printf 'source = "%s"\n' "$3"; printf '\n'; }
REG='registry+https://github.com/rust-lang/crates.io-index'

t "a Cargo change that adds no registry or git package raises no dependency trigger"
setup
ISSUE_BODY='gate=glue'
{ lock_pkg serde 1.0.0 "$REG"; lock_pkg app 0.1.0; } >Cargo.lock
printf '[package]\nname = "app"\n' >Cargo.toml
base=$(commit lock)
{ lock_pkg serde 1.0.0 "$REG"; lock_pkg app 0.1.0; lock_pkg core 0.1.0; } >Cargo.lock
printf '[package]\nname = "app"\n[dev-dependencies]\nserde = "1"\n' >Cargo.toml
head=$(commit internal)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.signoff_triggers, .dep_exempt]' '[[],["Cargo.lock","Cargo.toml"]]'

t "a new registry package, a bumped version or a Cargo.toml-only change keeps the dependency trigger"
setup
ISSUE_BODY='gate=glue'
{ lock_pkg serde 1.0.0 "$REG"; lock_pkg app 0.1.0; } >Cargo.lock
printf '[package]\nname = "app"\n' >Cargo.toml
base=$(commit lock)
{ lock_pkg serde 1.0.0 "$REG"; lock_pkg evil 0.1.0 "$REG"; lock_pkg app 0.1.0; } >Cargo.lock
head=$(commit new)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_contains "dependencies or licenses changed: Cargo.lock"
git checkout -q "$base"
{ lock_pkg serde 1.0.1 "$REG"; lock_pkg app 0.1.0; } >Cargo.lock
head=$(commit bump)
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_contains "dependencies or licenses changed: Cargo.lock"
git checkout -q "$base"
printf '[package]\nname = "app"\n# x\n' >Cargo.toml
head=$(commit manifest)
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_contains "dependencies or licenses changed: Cargo.toml"

shard_files() { local d=$1 n=$2 i; mkdir -p "$d"; for ((i = 0; i < n; i++)); do echo "line $i"; done >"$d/f.rs"; }

t "Sharded review on: a diff in shards of at most 400 lines raises no size trigger"
setup
ISSUE_BODY='gate=glue'
printf -- '- **Sharded review:** on\n' >>CLAUDE.md
base=$(commit settings)
shard_files crate_a 300; shard_files crate_b 300; shard_files crate_c 100
head=$(commit big)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.signoff_triggers, .sharded, [.shards[] | [.id, .lines, .files]]]' '[[],true,[["S1",300,["crate_a/f.rs"]],["S2",400,["crate_b/f.rs","crate_c/f.rs"]]]]'

t "Sharded review off or unset keeps the size trigger and lists no shards"
setup
ISSUE_BODY='gate=glue'
shard_files crate_a 300; shard_files crate_b 300
head=$(commit big)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, .shards]' '[false,[]]'
assert_contains "600 changed lines, over 400"

t "DEVFLOW_SHARDED_REVIEW=on overrides the setting"
DEVFLOW_SHARDED_REVIEW=on run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, (.shards | length), .signoff_triggers]' '[true,2,[]]'

t "a file over the limit is cut into head-side line ranges that share the limit"
setup
ISSUE_BODY='gate=glue'
printf -- '- **Sharded review:** on\n' >>CLAUDE.md
base=$(commit settings)
shard_files crate_a 500
head=$(commit one)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, .signoff_triggers, [.shards[] | [.lines, .files]]]' '[true,[],[[400,["crate_a/f.rs#1-400"]],[100,["crate_a/f.rs#401-500"]]]]'

t "a deleted file over the limit cannot be ranged, and a diff over 3000 lines stays a person's even sharded"
setup
ISSUE_BODY='gate=glue'
printf -- '- **Sharded review:** on\n' >>CLAUDE.md
shard_files crate_a 500
base=$(commit settings)
git rm -q crate_a/f.rs
head=$(commit drop)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, .shards]' '[false,[]]'
assert_contains "a shard cannot be split under 400: crate_a/f.rs"
git checkout -q "$base"
for c in a b c d e f g h i j k l m n o p q; do shard_files "crate_$c" 250; done
head=$(commit huge)
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_contains "sharded review covers at most 3000"

t "only a file over the limit is ranged; a small edit to a big file stays whole"
setup
ISSUE_BODY='gate=glue'
printf -- '- **Sharded review:** on\n' >>CLAUDE.md
mkdir -p crate_a
for ((i = 1; i <= 2000; i++)); do echo "line $i"; done >crate_a/f.rs
base=$(commit settings)
for ((i = 1; i <= 500; i++)); do echo "new $i"; done >crate_a/g.rs
sed -i '1000a inserted' crate_a/f.rs
head=$(commit mixed)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, [.shards[] | .files]]' '[true,[["crate_a/f.rs"],["crate_a/g.rs#1-400"],["crate_a/g.rs#401-500"]]]'

t "a directory over the limit splits one level further"
setup
ISSUE_BODY='gate=glue'
printf -- '- **Sharded review:** on\n' >>CLAUDE.md
base=$(commit settings)
shard_files crate/src/sim 300; shard_files crate/src/ui 300
head=$(commit nested)
use_gh_stub
run "$SCRIPTS/pr-facts" --range "$base..$head" --issue 7
assert_json '[.sharded, [.shards[] | .files]]' '[true,[["crate/src/sim/f.rs"],["crate/src/ui/f.rs"]]]'
