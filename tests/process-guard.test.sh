# shellcheck shell=bash disable=SC2016 # fixtures hold literal $ and backticks
# process-guard: PreToolUse hook that denies stopping processes the agent did not start.

guard() { # <command> [tool]: runs the hook on one tool call
  run bash -c '"$1" <<<"$2"' _ "$SCRIPTS/process-guard" \
    "$(jq -cn --arg c "$1" --arg t "${2:-Bash}" '{tool_name:$t, tool_input:{command:$c}}')"
}
denied() { assert_rc 0; assert_json '.hookSpecificOutput.permissionDecision' '"deny"'; assert_contains "Denied by process-guard"; }
passes() { assert_rc 0; assert_out ""; }

t "a kill by a kept PID or job spec passes"
guard 'cargo run & pid=$!; sleep 2; kill "$pid"'; passes
guard 'kill -9 $pid'; passes
guard 'kill -- -"$pgid"'; passes
guard 'kill %1'; passes
guard 'kill -s TERM "$server_pid"'; passes

t "a kill by name is denied"
guard 'pkill -f python'; denied
guard 'killall node'; denied
guard 'sudo pkill cargo'; denied
guard 'taskkill /F /IM python.exe'; denied
guard 'taskkill.exe /im node.exe /f'; denied
guard 'Stop-Process -Name dotnet -Force' PowerShell; denied

t "a kill by a PID number written into the command is denied"
guard 'kill 4242'; denied
guard 'kill -9 4242'; denied
guard 'taskkill /PID 4242 /F'; denied
guard 'Stop-Process -Id 4242' PowerShell; denied
guard 'Stop-Process -Id $p.Id' PowerShell; passes
guard 'taskkill /PID $pid /T'; passes

t "a kill by PIDs from a process listing is denied"
guard 'kill $(pgrep node)'; denied
guard 'ps aux | grep python | awk "{print \$2}" | xargs kill'; denied
guard 'Get-Process node | Stop-Process' PowerShell; denied
guard 'pgrep -f eval | xargs -r kill -9'; denied
guard '$proc | Stop-Process' PowerShell; passes

t "a kill inside a nested shell or after another statement is denied"
guard 'bash -c "pkill -f runner"'; denied
guard 'cd app && killall cargo'; denied
guard 'pwsh -Command "Stop-Process -Name node"'; denied
guard 'cmd /c taskkill /IM node.exe'; denied
guard '(pkill node)'; denied

t "wmic and CIM terminations are denied"
guard 'wmic process where name="node.exe" delete'; denied
guard 'Get-CimInstance Win32_Process | Invoke-CimMethod -MethodName Terminate' PowerShell; denied

t "a PID read back from the command's own PID file or job list passes"
guard 'kill $(cat server.pid)'; passes
guard 'kill "$(cat server.pid)"'; passes
guard 'kill $(jobs -p)'; passes

t "a kill by port is denied"
guard 'kill $(lsof -t -i:8080)'; denied
guard 'fuser -k 8080/tcp'; denied
guard 'npx kill-port 3000'; denied
guard 'kill -9 $(pgrep -f eval | head -1)'; denied

t "a kill mentioned in quoted text or a heredoc body passes"
guard 'git commit -m "guard; kill 4242 no longer allowed"'; passes
guard 'echo "use kill %1 && never pkill"'; passes
guard $'git commit -F - <<EOF\nfeat: x\n\npkill -f python is now denied\nEOF'; passes
guard $'cat <<\'EOF\' >notes\nkill 42\nEOF\npkill node'; denied

t "commands that only mention processes pass"
guard 'ps aux'; passes
guard 'git commit -m "kill the flaky test"'; passes
guard 'grep -rn pkill docs'; passes
guard 'cargo test -p skill_tree'; passes
guard 'echo done'; passes

t "other tools are ignored and a denial is logged"
guard 'pkill node' Read; passes
log=$(mktemp)
DEVFLOW_HOOK_LOG=$log guard 'pkill node'; denied
[[ $(cat "$log") == *'process-guard: denied `pkill node`'* ]] || _fail "log was: $(cat "$log")"
