# shellcheck shell=bash disable=SC2016 # fixtures hold literal backticks
# claude-setting: reads a devflow setting from CLAUDE.md.

md=$(mktemp)
printf '# P\n- **Gate command:** `just check`\n- **Stop gate:** `on` (runs the gate)\n- **Domain-logic paths:**\n  - `core/**`\n  - `rules/src/a.rs`\n- **Docs directory:** `none`\n- **Base branch:** `dev`\n' >"$md"

t "value prints the first backticked value"
run "$SCRIPTS/claude-setting" value "Gate command" "$md"
assert_rc 0; assert_out "just check"
run "$SCRIPTS/claude-setting" value "Stop gate" "$md"
assert_out "on"

t "globs prints every value of a nested list"
run "$SCRIPTS/claude-setting" globs "Domain-logic paths" "$md"
assert_rc 0; assert_out $'core/**\nrules/src/a.rs'

t "a missing setting or none is unset"
run "$SCRIPTS/claude-setting" value "Mutation command" "$md"
assert_rc 1; assert_out ""
run "$SCRIPTS/claude-setting" value "Docs directory" "$md"
assert_rc 1

t "CRLF line endings are read the same"
crlf=$(mktemp); sed 's/$/\r/' "$md" >"$crlf"
run "$SCRIPTS/claude-setting" globs "Domain-logic paths" "$crlf"
assert_out $'core/**\nrules/src/a.rs'

t "a bad mode or unreadable file is a usage error"
run "$SCRIPTS/claude-setting" list "Gate command" "$md"; assert_rc 2
run "$SCRIPTS/claude-setting" value "Gate command" /nonexistent/CLAUDE.md; assert_rc 2
