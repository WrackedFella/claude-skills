# shellcheck shell=bash disable=SC2016,SC2089,SC2090 # fixtures hold literal $, backticks and JSON
# step-check: required orchestrate calls from a transcript, report and hook modes.

dir=$(mktemp -d)
user() { jq -cn --arg t "$1" '{type:"user", message:{content:$t}}'; }
call() { jq -cn --arg n "$1" --argjson i "$2" '{type:"assistant", message:{content:[{type:"tool_use", name:$n, input:$i}]}}'; }
agent() { call Agent "$(jq -cn --arg s "devflow:$1" --arg p "${2:-}" '{subagent_type:$s, prompt:$p}')"; }
skill() { call Skill "$(jq -cn --arg s "$1" '{skill:$s}')"; }
bash_call() { call Bash "$(jq -cn --arg c "$1" '{command:$c}')"; }
agree() { bash_call '"${CLAUDE_PLUGIN_ROOT}/scripts/intake-agree" a.md b.md'; }
guard() { bash_call '${CLAUDE_PLUGIN_ROOT}/scripts/test-guard --since abc123 --marker x'; }
ship() { bash_call 'gh pr create --base dev --title "feat: x" --body-file pr.md'; }
# A work item read and its output, as the transcript records them.
fetched() { # body [command] [call-id]
  local cmd=${2:-gh issue view 12 --json title,body,labels,state} id=${3:-f1}
  call Bash "$(jq -cn --arg c "$cmd" '{command:$c}')" | jq -c --arg id "$id" '.message.content[0].id=$id'
  jq -cn --arg id "$id" --arg b "$1" '{type:"user", message:{content:[{type:"tool_result", tool_use_id:$id, content:({body:$b} | tojson)}]}}'
}
# The orchestrate skill's own text, injected as a user message, with its example header.
skill_text() { jq -cn --rawfile t "$REPO/plugins/devflow/skills/orchestrate/SKILL.md" '{type:"user", isMeta:true, message:{content:[{type:"text", text:$t}]}}'; }
say() { jq -cn --arg t "$1" '{type:"assistant", message:{content:[{type:"text", text:$t}]}}'; }

full_run() {
  user "/devflow:orchestrate 12"
  skill_text
  fetched "<!-- board: gate=glue; eligible=yes -->"
  agent design-critic "Mode: intake"
  agent design-critic "Mode: intake"
  agree
  agent test-writer
  agent implementer
  agent test-writer "challenge"
  skill simplify
  guard
  bash_call "just mutants"
  skill devflow:comment-audit
  skill devflow:wiki
  agent reviewer; ship
  say "Done."
}
printf '# Project\nDocs directory: wiki/\nDomain-test review: `agent`\n' >"$dir/CLAUDE.md"

t "a complete glue run reports nothing missing"
full_run >"$dir/full.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/full.jsonl"
assert_rc 0
assert_json .missing '[]'
assert_json .gate_class '"glue"'

t "a run without the challenge round is missing it"
full_run | grep -v '"prompt":"challenge"' >"$dir/nochallenge.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/nochallenge.jsonl"
assert_rc 1
assert_json .missing '["challenge"]'

t "mutation testing before the last code change does not count"
{ user "/devflow:orchestrate 12 gate=glue"; agent design-critic; agree; agent test-writer; agent implementer
  bash_call "just mutants"; agent test-writer challenge; guard; skill simplify; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/late.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/late.jsonl"
assert_rc 1
assert_json .missing '["mutation"]'

t "a domain item requires test review when the project delegates it to an agent"
full_run | sed 's/gate=glue/gate=domain/' >"$dir/domain.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/domain.jsonl"
assert_rc 1
assert_json .missing '["test-review"]'

t "a domain item needs no test-critic call when a human reviews tests"
printf 'Domain-test review: required\n' >"$dir/human.md"
run "$SCRIPTS/step-check" --claude-md "$dir/human.md" "$dir/domain.jsonl"
assert_rc 0
assert_json .required '["intake","intake-agree","tests","implement","challenge","simplify","guard","mutation","comments","review","ship"]'

t "builder briefs stand in for test-writer and implementer"
{ user "/devflow:orchestrate 3 gate=glue"; agent design-critic; agree; agent builder "Mode: tests"
  call SendMessage '{"to":"builder","message":"Mode: implement"}'
  call SendMessage '{"to":"builder","message":"Mode: challenge"}'
  skill simplify; guard; bash_call "just mutants"; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/builder.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/builder.jsonl"
assert_rc 0

t "a run that skipped the test guard is stopped"
full_run | grep -v 'test-guard' >"$dir/noguard.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/noguard.jsonl"
assert_rc 1
assert_json .missing '["guard"]'

t "a test-guard call before the last worker call does not count"
{ user "/devflow:orchestrate 12 gate=glue"; agent design-critic; agree; agent test-writer; agent implementer; guard
  agent test-writer challenge; skill simplify; bash_call "just mutants"; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/lateguard.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/lateguard.jsonl"
assert_rc 1
assert_json .missing '["guard"]'

t "a command that only mentions test-guard is not a guard call"
full_run | grep -v 'test-guard' >"$dir/mention.jsonl"
bash_call 'git commit -m "wire test-guard" && cat scripts/test-guard' >>"$dir/mention.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/mention.jsonl"
assert_rc 1
assert_json .missing '["guard"]'

t "quoted and heredoc mentions of test-guard are not guard calls"
full_run | grep -v 'test-guard' >"$dir/quoted.jsonl"
bash_call 'gh pr comment 5 --body "notes; test-guard not run"' >>"$dir/quoted.jsonl"
bash_call $'git commit -F - <<EOF\nscripts/test-guard skipped\nEOF' >>"$dir/quoted.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/quoted.jsonl"
assert_json .missing '["guard"]'

t "a guard call behind env assignments or timeout counts"
full_run | grep -v 'test-guard' >"$dir/prefixed.jsonl"
bash_call 'LC_ALL=C timeout 600 ${CLAUDE_PLUGIN_ROOT}/scripts/test-guard --since a' >>"$dir/prefixed.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/prefixed.jsonl"
assert_rc 0

t "a mode-less guard-failure message to the builder is not an unlabelled brief"
{ user "/devflow:orchestrate 3 gate=glue"; agent design-critic; agree; agent builder "Mode: tests"
  call SendMessage '{"to":"builder","message":"The guard failed: restore x."}'
  call SendMessage '{"to":"builder","message":"Mode: implement"}'
  call SendMessage '{"to":"builder","message":"Mode: challenge"}'
  skill simplify; guard; bash_call "just mutants"; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/rebrief.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/rebrief.jsonl"
assert_rc 0

t "--help prints the exit codes"
run "$SCRIPTS/step-check" --help
assert_contains "3 when the"

t "intake without the agreement script is stopped"
full_run | grep -v 'intake-agree' >"$dir/noagree.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/noagree.jsonl"
assert_rc 1
assert_json .missing '["intake-agree"]'

t "a builder brief without a Mode line is one finding"
{ user "/devflow:orchestrate 45 gate=glue"; agent design-critic; agree; agent builder "Build the item."
  skill simplify; guard; bash_call "just mutants"; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/unlabelled.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/unlabelled.jsonl"
assert_rc 1
assert_json .missing '["unlabelled brief"]'

t "intake after the first test-writer call does not count"
{ user "/devflow:orchestrate 3 gate=glue"; agent test-writer; agent design-critic; agent implementer
  agent test-writer; guard; skill simplify; bash_call "just mutants"; skill comment-audit; skill wiki; agent reviewer; ship
} >"$dir/lateintake.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/lateintake.jsonl"
assert_rc 1
assert_json .missing '["intake"]'

t "subagent calls do not count toward the main loop"
full_run | jq -c 'if ((.message.content | arrays | .[0].input.subagent_type) // "") == "devflow:reviewer" then .isSidechain = true else . end' >"$dir/side.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/side.jsonl"
assert_rc 1
assert_json .missing '["review"]'

t "a change after the last review is stopped until it is re-checked"
{ full_run; agent builder "Mode: challenge fix the finding"; guard; bash_call "just mutants"; } >"$dir/unreviewed.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/unreviewed.jsonl"
assert_rc 1
assert_json .missing '["review"]'
{ cat "$dir/unreviewed.jsonl"; agent reviewer; } >"$dir/rechecked.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/rechecked.jsonl"
assert_rc 0

t "a run that labelled itself agent-paused owes no later step"
{ user "/devflow:orchestrate 3"; agent design-critic; bash_call "gh issue edit 3 --add-label agent-paused"; } >"$dir/paused.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/paused.jsonl"
assert_rc 0
assert_json .paused 'true'

t "a run that reports the pause comment has paused"
{ user "/devflow:orchestrate 3"; agent design-critic; say "**Paused: needs a human answer**"; } >"$dir/reported.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/reported.jsonl"
assert_rc 0
assert_json .paused 'true'

t "a resumed run owes everything but intake"
{ user "/devflow:orchestrate 3 gate=glue"; bash_call "gh issue edit 3 --remove-label agent-paused"; } >"$dir/resumed.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/resumed.jsonl"
assert_rc 1
assert_json '.missing | index("intake")' 'null'
assert_json .paused 'false'

t "docs are required only when the project names a docs directory"
printf 'Domain-test review: agent\n' >"$dir/nodocs.md"
full_run | grep -v '"skill":"devflow:wiki"' >"$dir/nowiki.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/nodocs.md" "$dir/nowiki.jsonl"
assert_rc 0
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/nowiki.jsonl"
assert_json .missing '["docs"]'

t "a headless execution log (one JSON array) reads the same as JSONL"
jq -s . "$dir/nochallenge.jsonl" >"$dir/array.json"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/array.json"
assert_rc 1
assert_json .missing '["challenge"]'

t "a transcript that is not an orchestrate run exits 3"
{ user "fix the typo"; say "Done."; } >"$dir/other.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/other.jsonl"
assert_rc 3

t "a missing transcript is a usage error"
run "$SCRIPTS/step-check" "$dir/nope.jsonl"
assert_rc 2

export TMPDIR="$dir"
block_state() { echo "$dir/devflow-step-check-$(printf %s "$1" | cksum | cut -d' ' -f1)"; }
# Builds a hook payload; "true" as the second argument makes it the stop after the last block,
# anything else starts the transcript's block count over.
hook_input() {
  if [[ ${2:-false} == true ]]; then echo 3 >"$(block_state "$1")"; else rm -f "$(block_state "$1")"; fi
  jq -cn --arg p "$1" --argjson a "${2:-false}" --arg c "$dir" '{transcript_path:$p, stop_hook_active:$a, cwd:$c}'
}

t "the hook blocks a headless stop with missing steps and names them"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nochallenge.jsonl")"
assert_rc 0
assert_json .decision '"block"'
assert_contains "challenge"

t "the hook lets the second stop through"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nochallenge.jsonl" true)"
assert_rc 0
assert_out ""

t "the hook blocks again when the model stops straight after a block, until the cap"
in=$(hook_input "$dir/nochallenge.jsonl")
for _ in 1 2 3; do
  run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(jq -c '.stop_hook_active = true' <<<"$in")"
  assert_json .decision '"block"'
done
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(jq -c '.stop_hook_active = true' <<<"$in")"
assert_out ""

t "DEVFLOW_STOP_BLOCKS sets the cap"
in=$(hook_input "$dir/nochallenge.jsonl")
run env GITHUB_ACTIONS=true DEVFLOW_STOP_BLOCKS=1 CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$in"
assert_json .decision '"block"'
run env GITHUB_ACTIONS=true DEVFLOW_STOP_BLOCKS=1 CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$in"
assert_out ""

t "the hook does nothing outside Actions"
run env -u GITHUB_ACTIONS CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nochallenge.jsonl")"
assert_rc 0
assert_out ""

for headless in CLAUDE_CODE_ENTRYPOINT=sdk-cli DEVFLOW_HEADLESS=true TF_BUILD=True; do
  t "the hook blocks outside Actions when $headless"
  run env -u GITHUB_ACTIONS "$headless" CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nochallenge.jsonl")"
  assert_rc 0
  assert_json .decision '"block"'
done

t "the hook does nothing in an attended session"
run env -u GITHUB_ACTIONS CLAUDE_CODE_ENTRYPOINT=cli CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nochallenge.jsonl")"
assert_rc 0
assert_out ""

t "the hook passes a complete run"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/full.jsonl")"
assert_rc 0
assert_out ""

t "a run that reviewed but never opened a PR is missing ship"
full_run | grep -v 'gh pr create' >"$dir/noship.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/noship.jsonl"
assert_rc 1
assert_json .missing '["ship"]'
assert_json .issue '"12"'

t "invoking the ship skill is not an open PR"
{ full_run | grep -v 'gh pr create'; skill devflow:ship; } >"$dir/skillonly.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/skillonly.jsonl"
assert_json .missing '["ship"]'

t "a mention of gh pr create in a comment is not an open PR"
{ full_run | grep -v 'gh pr create'; bash_call 'gh issue comment 12 --body "will gh pr create later"'; } >"$dir/mention.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/mention.jsonl"
assert_json .missing '["ship"]'

t "the hook's first stop names the missing PR"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/noship.jsonl")"
assert_json .decision '"block"'
assert_contains "ship"

# The second stop with no PR comments and labels the item; gh is the test stub.
export PATH="$REPO/tests/bin:$PATH" GH_LOG="$dir/gh.log"
prs=0
gh_stub() { case $* in "pr list"*) echo "$prs" ;; "api "*"/issues/"*) echo "{\"state_reason\":\"${reason:-}\"}" ;; "api "*"/pulls"*) echo "${merged:-[]}" ;; "issue edit"*) echo "$GH_TOKEN" >"${GH_LOG}.token" ;; esac; }
export -f gh_stub
second() { : >"$GH_LOG"; run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$1" true)"; }

t "the second stop without a PR pauses the item: a Paused comment and agent-paused"
second "$dir/noship.jsonl"
assert_rc 0
assert_out ""
grep -q '^issue comment 12 --body Paused: needs a human answer' "$GH_LOG" || _fail "no pause comment: $(cat "$GH_LOG")"
grep -q 'starting with `Resume`' "$GH_LOG" || _fail "no resume line: $(cat "$GH_LOG")"
grep -q '^issue edit 12 --add-label agent-paused' "$GH_LOG" || _fail "no label: $(cat "$GH_LOG")"
grep -q 'needs-human' "$GH_LOG" && _fail "labelled needs-human"

t "the pause comment lists the commands the run was denied"
{ full_run | grep -v 'gh pr create'
  call Bash '{"command":"git diff $(git merge-base origin/dev HEAD)"}' | jq -c '.message.content[0].id="d1"'
  jq -cn '{type:"user", message:{content:[{type:"tool_result", tool_use_id:"d1", is_error:true, content:"Permission to use Bash has been denied."}]}}'
} >"$dir/denied.jsonl"
second "$dir/denied.jsonl"
grep -q 'merge-base origin/dev HEAD' "$GH_LOG" || _fail "denied command not listed: $(cat "$GH_LOG")"
grep -q 'No question is open: the run was denied' "$GH_LOG" || _fail "no denial reason: $(cat "$GH_LOG")"

t "the second stop leaves an item alone when a PR for it is already open"
prs=1; export prs
second "$dir/noship.jsonl"
grep -q '^issue comment' "$GH_LOG" && _fail "commented despite an open PR"

t "the second stop leaves an item closed as completed alone"
prs=0; reason=completed; export reason
second "$dir/noship.jsonl"
grep -q '^issue comment' "$GH_LOG" && _fail "paused a completed item"
reason=not_planned
second "$dir/noship.jsonl"
grep -q '^issue comment' "$GH_LOG" || _fail "no pause for an item closed unfinished"
unset reason

t "the second stop leaves alone a run whose PR for this head already merged"
landed_repo="$dir/merged-repo"; git init -q "$landed_repo"
git -C "$landed_repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m one
sha=$(git -C "$landed_repo" rev-parse HEAD)
pull() { jq -cn --arg s "$1" --arg b "$2" '[{number:1517, merged_at:"2026-12-26T00:00:00Z", head:{sha:$s}, body:$b}]'; }
merged_stop() { : >"$GH_LOG"; run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/noship.jsonl" true | jq -c --arg c "$landed_repo" '.cwd=$c')"; }
merged=$(pull "$sha" "Closes #12"); export merged
merged_stop
grep -q "commits/$sha/pulls" "$GH_LOG" || _fail "head not looked up: $(cat "$GH_LOG")"
grep -q '^issue comment' "$GH_LOG" && _fail "paused a merged run"
for other in "$(pull "$sha" "Closes #120")" "$(pull 0000000 "Closes #12")"; do
  merged=$other
  merged_stop
  grep -q '^issue comment' "$GH_LOG" || _fail "no pause for a PR that is not this run's: $other"
done
unset merged

t "the second stop leaves a paused run alone"
prs=0
second "$dir/paused.jsonl"
grep -q '^issue comment' "$GH_LOG" && _fail "commented on a paused run"

t "the second stop leaves a run that opened its PR alone"
second "$dir/full.jsonl"
grep -q '^issue comment' "$GH_LOG" && _fail "commented on a shipped run"

t "the first block lists the denied commands so the run stops retrying them"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/denied.jsonl")"
assert_json .decision '"block"'
assert_contains "merge-base origin/dev HEAD"

t "every stop of an orchestrate run pushes the work branch, and never the base branch"
work="$dir/work"; git init -q --bare "$dir/remote.git"; git init -q -b feat/x "$work"
git -C "$work" -c user.name=t -c user.email=t@t commit -q --allow-empty -m one
git -C "$work" remote add origin "$dir/remote.git"
export GITHUB_STEP_SUMMARY="$dir/summary.md"
push_input() { jq -cn --arg p "$dir/noship.jsonl" --arg c "$work" '{transcript_path:$p, stop_hook_active:false, cwd:$c}'; }
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(push_input)"
git -C "$dir/remote.git" rev-parse -q --verify refs/heads/feat/x >/dev/null || _fail "work branch not pushed"
grep -q 'pushed feat/x' "$GITHUB_STEP_SUMMARY" || _fail "no summary note: $(cat "$GITHUB_STEP_SUMMARY")"
git -C "$work" checkout -q -b dev
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(push_input)"
git -C "$dir/remote.git" rev-parse -q --verify refs/heads/dev >/dev/null && _fail "pushed the base branch"

t "the pause comment says what the remote holds, and a failed push says the commits are lost"
second_in() { : >"$GH_LOG"; run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" "$@" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(jq -cn --arg p "$dir/noship.jsonl" --arg c "$work" '{transcript_path:$p, stop_hook_active:true, cwd:$c}')"; }
git -C "$work" checkout -q feat/x
second_in
grep -q 'is pushed at' "$GH_LOG" || _fail "no pushed note: $(cat "$GH_LOG")"
git -C "$work" -c user.name=t -c user.email=t@t commit -q --allow-empty -m two
git -C "$work" remote set-url origin "$dir/missing.git"
second_in
grep -q 'push of `feat/x` failed' "$GH_LOG" || _fail "no failed-push note: $(cat "$GH_LOG")"
grep -q 'lost with it' "$GH_LOG" || _fail "no lost-work note: $(cat "$GH_LOG")"

t "a rescue token replaces the action's token for the pause calls"
second_in GH_TOKEN=expired DEVFLOW_RESCUE_TOKEN=rescue123
[[ $(cat "$GH_LOG.token") == rescue123 ]] || _fail "pause did not use the rescue token: $(cat "$GH_LOG.token")"

t "a slash command recorded as command tags still names the item"
{ user $'<command-message>devflow:orchestrate</command-message>\n<command-name>/devflow:orchestrate</command-name>\n<command-args>1204</command-args>'; agent design-critic; } >"$dir/tags.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/tags.jsonl"
assert_json .issue '"1204"'

t "the second stop pauses the item named by the event payload when the transcript has no number"
{ user $'<command-message>devflow:orchestrate</command-message>\n<command-name>/devflow:orchestrate</command-name>'; agent design-critic; } >"$dir/nonumber.jsonl"
jq -cn '{issue:{number:77}}' >"$dir/event.json"
: >"$GH_LOG"
run env GITHUB_ACTIONS=true GITHUB_EVENT_PATH="$dir/event.json" CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nonumber.jsonl" true)"
grep -q '^issue edit 77 --add-label agent-paused' "$GH_LOG" || _fail "event item not paused: $(cat "$GH_LOG")"
jq -cn '{inputs:{issue:"78"}}' >"$dir/event.json"
: >"$GH_LOG"
run env GITHUB_ACTIONS=true GITHUB_EVENT_PATH="$dir/event.json" CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/nonumber.jsonl" true)"
grep -q '^issue edit 78 --add-label agent-paused' "$GH_LOG" || _fail "dispatch item not paused: $(cat "$GH_LOG")"

t "every stop is noted in the file the workflow prints, including a stop that needed no action"
export DEVFLOW_HOOK_LOG="$dir/hooks.log"; : >"$DEVFLOW_HOOK_LOG"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/full.jsonl")"
grep -q 'step-check: complete run' "$DEVFLOW_HOOK_LOG" || _fail "no note: $(cat "$DEVFLOW_HOOK_LOG")"
: >"$DEVFLOW_HOOK_LOG"
{ user "just a chat"; } >"$dir/chat.jsonl"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/chat.jsonl")"
grep -q 'not an orchestrate run' "$DEVFLOW_HOOK_LOG" || _fail "no note: $(cat "$DEVFLOW_HOOK_LOG")"
: >"$DEVFLOW_HOOK_LOG"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/missing.jsonl")"
assert_rc 2
grep -q 'no transcript' "$DEVFLOW_HOOK_LOG" || _fail "no note: $(cat "$DEVFLOW_HOOK_LOG")"
unset DEVFLOW_HOOK_LOG

t "a pr-review run that only mentions orchestrate is not an orchestrate run and is never paused"
{ user "/devflow:pr-review 5 --out /tmp/r.json --write-only"
  jq -cn '{type:"user", message:{content:[{type:"text", text:"Resolve Standards as `devflow:orchestrate`'"'"'s section does."}]}}'
  jq -cn '{type:"user", message:{content:[{type:"tool_result", tool_use_id:"x", content:"see /devflow:orchestrate 12 and devflow:orchestrate"}]}}'
  say "Verdict: approve"; } >"$dir/prreview.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/prreview.jsonl"
assert_rc 3
: >"$GH_LOG"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/prreview.jsonl" true)"
assert_rc 0
[[ ! -s $GH_LOG ]] || _fail "gh called: $(cat "$GH_LOG")"

t "the hook log names the builder modes the briefs carried"
export DEVFLOW_HOOK_LOG="$dir/modes.log"; : >"$DEVFLOW_HOOK_LOG"
{ user "/devflow:orchestrate 3 gate=glue"; agent design-critic; agent builder "Mode: tests"; agent builder "Mode:implement"; } >"$dir/modes.jsonl"
run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR="$dir" bash -c '"$1" --hook <<<"$2"' _ "$SCRIPTS/step-check" "$(hook_input "$dir/modes.jsonl")"
grep -q 'modes seen: tests,implement' "$DEVFLOW_HOOK_LOG" || _fail "no modes: $(cat "$DEVFLOW_HOOK_LOG")"
unset DEVFLOW_HOOK_LOG

refactor_run() { # header kind line, then the steps of a refactor item
  user "/devflow:orchestrate 12"
  skill_text
  fetched "<!-- board: gate=glue; eligible=yes; kind=refactor -->"
  agent design-critic "Mode: intake"
  agent design-critic "Mode: intake"
  agree
  agent builder "Mode: refactor"
  skill simplify
  bash_call '${CLAUDE_PLUGIN_ROOT}/scripts/test-guard --base abc123 --moves --marker x'
  bash_call "just mutants"
  skill devflow:comment-audit
  skill devflow:wiki
  agent reviewer; ship
  say "Done."
}

t "a refactor item needs a builder refactor call and a test guard, not tests, implement or challenge"
refactor_run >"$dir/refactor.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/refactor.jsonl"
assert_rc 0
assert_json .missing '[]'
assert_json .kind '"refactor"'

t "a refactor item without the test guard is missing it"
refactor_run | grep -v 'test-guard' >"$dir/refactor-noguard.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/refactor-noguard.jsonl"
assert_rc 1
assert_json .missing '["guard"]'

t "a refactor item that never ran the refactor builder is missing it"
refactor_run | grep -v 'Mode: refactor' >"$dir/refactor-nobuilder.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/refactor-nobuilder.jsonl"
assert_json '.missing | index("refactor") != null' 'true'

t "an item without the header kind still owes tests, implement and challenge, however the run labels itself"
full_run | sed 's/"prompt":"challenge"/"prompt":"Mode: refactor"/' | grep -v '"subagent_type":"devflow:implementer"' >"$dir/selflabel.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/selflabel.jsonl"
assert_rc 1
assert_json .kind '"standard"'
assert_json '.missing | index("implement") != null' 'true'

t "a kind=refactor that first appears after the item was read does not change the kind"
{ user "/devflow:orchestrate 12"; fetched "<!-- board: gate=glue; eligible=yes -->"
  fetched "<!-- board: gate=glue; kind=refactor -->" "gh issue view 12 --json body" f2; agent design-critic; } >"$dir/late-kind.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/late-kind.jsonl"
assert_json .kind '"standard"'

t "the skill's example header does not make a domain item a glue refactor"
{ user "/devflow:orchestrate 12"; skill_text; fetched "<!-- board: gate=domain; eligible=yes -->"
  agent design-critic; agree; } >"$dir/skilltext.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/skilltext.jsonl"
assert_json .kind '"standard"'
assert_json .gate_class '"domain"'
assert_json '.required | index("test-review") != null' 'true'
assert_json '.missing | index("implement") != null' 'true'

t "only a fetch of the run's own item sets the gate class and kind"
{ user "/devflow:orchestrate 12"; skill_text
  fetched "<!-- board: gate=glue; kind=refactor -->" "gh issue view 120 --json body" o1
  fetched "<!-- board: gate=glue; kind=refactor -->" "gh issue view 12 --json comments" o2
  fetched "<!-- board: gate=glue; kind=refactor -->" "cat SKILL.md" o3
  fetched "<!-- board: gate=domain -->"; } >"$dir/others.jsonl"
run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/others.jsonl"
assert_json .kind '"standard"'
assert_json .gate_class '"domain"'

t "every form of reading the item is recognised"
for cmd in "gh issue view 12" "gh issue view 12 --repo o/r --json body -q .body" "gh issue view https://github.com/o/r/issues/12" \
  "gh api repos/o/r/issues/12" "az boards work-item show --id 12 --output json"; do
  { user "/devflow:orchestrate 12"; fetched "<!-- board: gate=domain -->" "$cmd"; } >"$dir/forms.jsonl"
  run "$SCRIPTS/step-check" --claude-md "$dir/CLAUDE.md" "$dir/forms.jsonl"
  assert_json .gate_class '"domain"'
done
