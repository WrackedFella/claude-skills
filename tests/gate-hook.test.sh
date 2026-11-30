# shellcheck shell=bash disable=SC2016 # fixtures hold literal backticks
# gate-hook: Stop hook that runs the gate when Stop gate is on and source changed.

setup() { # <gate command> [stop gate value]
  git_repo
  printf '# P\n- **Gate command:** `%s`\n- **Stop gate:** `%s`\n' "$1" "${2:-on}" >CLAUDE.md
  echo 'fn a() {}' >lib.rs
  commit base >/dev/null
  export CLAUDE_PROJECT_DIR=$PWD
}
hook() { run bash -c '"$1" <<<"$2"' _ "$SCRIPTS/gate-hook" "${1:-{\}}"; }

t "no source change does not run the gate"
setup 'echo ran >gate.out; exit 1'
hook
assert_rc 0
[[ ! -e gate.out ]] || _fail "the gate ran"

t "a changed source file with a failing gate blocks with its output"
setup 'echo boom; exit 1'
echo 'fn b() {}' >>lib.rs
hook
assert_rc 2
assert_err_contains "The gate failed on uncommitted changes"
assert_err_contains "boom"

t "an untracked source file with a passing gate is allowed"
setup 'true'
echo x >new.cs
hook
assert_rc 0

t "a second stop after a block goes through"
setup 'exit 1'
echo 'fn b() {}' >>lib.rs
hook '{"stop_hook_active": true}'
assert_rc 0

t "Stop gate off, or a change outside source, does nothing"
setup 'exit 1' off
echo 'fn b() {}' >>lib.rs
hook
assert_rc 0
setup 'exit 1'
echo notes >README.md
hook
assert_rc 0

t "Stop gate on with no gate command is reported and not run"
git_repo
printf '# P\n- **Stop gate:** `on`\n' >CLAUDE.md
echo 'fn a() {}' >lib.rs
commit base >/dev/null
export CLAUDE_PROJECT_DIR=$PWD
echo 'fn b() {}' >>lib.rs
hook
assert_rc 1
assert_err_contains "no Gate command"
