# shellcheck shell=bash disable=SC2016,SC2089,SC2090 # fixtures hold literal $, backticks and JSON
# review-check: the Stop hook that keeps a headless pr-review from ending without its review file.

dir=$(mktemp -d)
out_file=$dir/review.json
# The record a headless slash command leaves (Claude Code 2.1.358).
invoke() { jq -cn --arg a "$1" '{type:"user", message:{content:"<command-message>devflow:pr-review</command-message>\n<command-name>/devflow:pr-review</command-name>\n<command-args>\($a)</command-args>"}}'; }
skill_text() { jq -cn '{type:"user", isMeta:true, message:{content:[{type:"text", text:"Arguments: `--out /elsewhere`. /devflow:pr-review --dry-run a..b 1"}]}}'; }
say() { jq -cn --arg t "$1" '{type:"assistant", message:{content:[{type:"text", text:$t}]}}'; }
# A Bash call and its result.
bash_result() { # command output
  jq -cn --arg c "$1" '{type:"assistant", message:{content:[{type:"tool_use", id:"b1", name:"Bash", input:{command:$c}}]}}'
  jq -cn --arg o "$2" '{type:"user", message:{content:[{type:"tool_result", tool_use_id:"b1", content:$o}]}}'
}
review() { jq -n --arg b "$1" '{event:"COMMENT", body:$b, commit_id:"abc"}' >"$out_file"; }
session() { invoke "${1:-12 --out $out_file --write-only}"; skill_text; say "Waiting on the finders."; }
# hook [env...] — runs the hook on $dir/s.jsonl in a headless environment.
hook() {
  run env TMPDIR="$dir" GITHUB_ACTIONS=true "$@" "$SCRIPTS/review-check" <<<"$(jq -cn --arg t "$dir/s.jsonl" --arg c "$dir" '{transcript_path:$t, cwd:$c}')"
}
reset() { rm -f "$dir"/devflow-review-check-* "$out_file"; }

t "a headless review with no review file is blocked"
reset; session >"$dir/s.jsonl"
hook
assert_rc 0
assert_json .decision '"block"'
assert_contains "$out_file"

t "a written review lets the run end"
reset; session >"$dir/s.jsonl"; review "Verdict: approve"
hook
assert_out ""

t "a file pr-post would refuse is still blocked"
reset; session >"$dir/s.jsonl"; review "Looks good"
hook
assert_json .decision '"block"'

t "a relative --out is resolved against the working directory"
reset; session "12 --out review.json" >"$dir/s.jsonl"; review "Verdict: reject"
hook
assert_out ""

t "a typed command is read as well as the recorded one"
reset; jq -cn --arg t "/devflow:pr-review 12 --out $out_file" '{type:"user", message:{content:$t}}' >"$dir/s.jsonl"
hook
assert_json .decision '"block"'

for stop in skip wait; do
  t "pr-facts stop $stop ends the run with no review"
  reset; { session; bash_result '${CLAUDE_PLUGIN_ROOT}/scripts/pr-facts 12 --out /tmp/f.json' "pr-facts: wrote /tmp/f.json (tier light, stop $stop)"; } >"$dir/s.jsonl"
  hook
  assert_out ""
done

t "pr-facts stop reject still owes a review"
reset; { session; bash_result 'scripts/pr-facts 12' "pr-facts: wrote /tmp/f.json (tier light, stop reject)"; } >"$dir/s.jsonl"
hook
assert_json .decision '"block"'

t "the stop text from another command does not count"
reset; { session; bash_result 'cat notes.txt' "pr-facts: wrote /tmp/f.json (tier light, stop skip)"; } >"$dir/s.jsonl"
hook
assert_json .decision '"block"'

t "a dry run is left alone"
reset; session "--dry-run a..b 7 /tmp/o.md" >"$dir/s.jsonl"
hook
assert_out ""

t "another skill's run is left alone"
reset; jq -cn '{type:"user", message:{content:"<command-name>/devflow:orchestrate</command-name>\n<command-args>12 --out x</command-args>"}}' >"$dir/s.jsonl"
hook
assert_out ""

t "an attended session is left alone"
reset; session >"$dir/s.jsonl"
run env -u CLAUDE_CODE_ENTRYPOINT -u TF_BUILD -u DEVFLOW_HEADLESS -u GITHUB_ACTIONS TMPDIR="$dir" "$SCRIPTS/review-check" <<<"$(jq -cn --arg t "$dir/s.jsonl" '{transcript_path:$t}')"
assert_rc 0
assert_out ""

for marker in TF_BUILD=True CLAUDE_CODE_ENTRYPOINT=sdk-cli DEVFLOW_HEADLESS=true; do
  t "$marker counts as headless"
  reset; session >"$dir/s.jsonl"
  hook GITHUB_ACTIONS= "$marker"
  assert_json .decision '"block"'
done

t "the block stops at the cap"
reset; session >"$dir/s.jsonl"
hook DEVFLOW_STOP_BLOCKS=2; assert_json .decision '"block"'
hook DEVFLOW_STOP_BLOCKS=2; assert_json .decision '"block"'
hook DEVFLOW_STOP_BLOCKS=2; assert_rc 0; assert_out ""

t "a missing transcript lets the stop through"
reset; rm -f "$dir/s.jsonl"
hook
assert_rc 0
assert_out ""
