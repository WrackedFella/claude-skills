# shellcheck shell=bash disable=SC2016 # fixtures hold literal backticks
# comment-refs: fails on added comments that reference issues, PRs or planning IDs.

setup() {
  git_repo
  printf '# P\n- **Base branch:** `main`\n' >CLAUDE.md
  printf 'fn a() {}\n' >lib.rs
  commit base >/dev/null
  git checkout -q -b feat
}

t "added comments naming issues, PRs or planning IDs fail with file and line"
setup
printf 'fn a() {}\n// fixes #42\n/// see ENG-F2-03\n' >lib.rs
printf '// PR 12 moved this\nconst x = 1; // F3-01\n * GH-7 tracking\n' >app.ts
run "$SCRIPTS/comment-refs"
assert_rc 1
assert_contains "lib.rs:2: // fixes #42"
assert_contains "lib.rs:3: /// see ENG-F2-03"
assert_contains "app.ts:1: // PR 12 moved this"
assert_contains "app.ts:3:  * GH-7 tracking"
assert_lacks "const x"
assert_err_contains "move that context to the commit message or the PR"

t "a code line or a non-source file with a reference passes"
setup
printf 'fn a() {}\nlet s = "#42";\n' >lib.rs
printf 'see #42\n' >notes.md
run "$SCRIPTS/comment-refs"
assert_rc 0

t "HTML entities, attributes, headings and external issue links pass"
setup
printf 'fn a() {}\n// renders &#123; literally\n#[derive(Debug)]\n// ## Errors\n// upstream bug: https://github.com/rust-lang/rust/issues/12345\n// a 2-phase F-string\n' >lib.rs
run "$SCRIPTS/comment-refs"
assert_rc 0

t "a comment added only in committed work on the branch counts, and the base comes from CLAUDE.md"
setup
printf 'fn a() {}\n// AB#99\n' >lib.rs
commit change >/dev/null
run "$SCRIPTS/comment-refs"
assert_rc 1
assert_contains "lib.rs:2: // AB#99"

t "an unknown base is a usage error"
setup
run "$SCRIPTS/comment-refs" --base nope
assert_rc 2
assert_err_contains "no merge base with 'nope'"
