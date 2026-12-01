# shellcheck shell=bash disable=SC2016 # fixtures hold literal $ and backticks
# bash-guard: PreToolUse hook that names the replacement for commands a headless run denies.

root=/work/repo
guard() { # <command> [env...]: runs the hook in Actions with the repository at $root
  local c=$1; shift
  run env GITHUB_ACTIONS=true CLAUDE_PROJECT_DIR=$root "$@" bash -c '"$1" <<<"$2"' _ "$SCRIPTS/bash-guard" \
    "$(jq -cn --arg c "$c" --arg r "$root" '{tool_name:"Bash", cwd:$r, tool_input:{command:$c}}')"
}
denied() { assert_rc 0; assert_json '.hookSpecificOutput.permissionDecision' '"deny"'; assert_contains "Denied by bash-guard"; }
passes() { assert_rc 0; assert_out ""; }

t "a heredoc python edit is denied and points at Edit"
guard $'cd /work/repo; python3 - <<\'E\'\nimport re\nE'
denied; assert_contains "Edit tool"

t "an interpreter or in-place sed is denied"
guard 'python3 fix.py'; denied
guard "sed -i 's/a/b/' src/lib.rs"; denied

t "a here-string, a read-only sed and a commit message naming python pass"
guard 'jq . <<<"$x"'; passes
guard 'sed -n 1,5p src/lib.rs'; passes
guard 'git commit -m "python3 notes"'; passes

t "recursive rm is denied; rm of one file passes"
guard 'rm -r /work/repo/proptest-regressions'; denied; assert_contains "Glob"
guard 'rm -rf target/x'; denied
guard 'rm src/tmp_probe.rs'; passes

t "an environment or auth probe is denied with the facts"
guard 'echo "GA=$GITHUB_ACTIONS REMOTE=$CLAUDE_CODE_REMOTE"'; denied; assert_contains "GITHUB_ACTIONS=true"
guard 'gh auth status'; denied; assert_contains "GH_TOKEN"
guard 'echo hello'; passes

t "a search outside the working directory is denied; inside it passes"
guard 'grep -rn "a\|b" /home/runner/work/moho --include=*.rs -l'; denied; assert_contains "Grep tool"
guard 'grep -rn foo /work/repo/src'; passes
guard 'grep foo src/lib.rs'; passes

t "cd chained to another command is denied"
guard 'cd /work/repo && ls'; denied
guard 'ls'; passes

t "a gh comment that writes the literal mention is denied; one that does not passes"
guard 'gh pr comment 5 --body "Resume with @claude on the PR"'; denied; assert_contains "mention of Claude"
guard 'gh pr comment 5 --body "Resume with a mention of Claude"'; passes

t "nothing is denied outside Actions or for another tool"
run env -u GITHUB_ACTIONS bash -c '"$1" <<<"$2"' _ "$SCRIPTS/bash-guard" '{"tool_name":"Bash","tool_input":{"command":"gh auth status"}}'
passes
run env GITHUB_ACTIONS=true bash -c '"$1" <<<"$2"' _ "$SCRIPTS/bash-guard" '{"tool_name":"Edit","tool_input":{"file_path":"a"}}'
passes

t "a denial is appended to the hook log"
log=$(mktemp); guard 'gh auth status' DEVFLOW_HOOK_LOG="$log"
grep -q 'bash-guard: denied `gh auth status`' "$log" || _fail "not logged: $(cat "$log")"
