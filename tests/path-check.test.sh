# shellcheck shell=bash disable=SC2016 # fixtures hold literal backticks
# path-check: fails when a path setting in CLAUDE.md matches no tracked file.

setup() {
  git_repo
  mkdir -p core/src app ci
  echo x >core/src/rules.rs; echo x >app/main.rs; echo x >ci/deploy.yml
}

t "every glob that matches a tracked file passes"
setup
printf '# P\n- **Domain-logic paths:**\n  - `core/**`\n  - `app/main.rs`\n- **Human-only paths:** `ci/*.yml`\n' >CLAUDE.md
commit >/dev/null
run "$SCRIPTS/path-check"
assert_rc 0
assert_out ""

t "a glob that matches nothing fails and names the setting"
setup
printf '# P\n- **Domain-logic paths:**\n  - `core/**`\n  - `engine/**`\n- **Security paths:** `infra/*.tf`\n' >CLAUDE.md
commit >/dev/null
run "$SCRIPTS/path-check"
assert_rc 1
assert_contains "path-check: Domain-logic paths: 'engine/**' matches no tracked file"
assert_contains "path-check: Security paths: 'infra/*.tf' matches no tracked file"
assert_lacks "'core/**'"

t "a renamed directory makes its glob stale; an untracked file does not count"
setup
printf '# P\n- **Domain-logic paths:**\n  - `core/src`\n' >CLAUDE.md
commit >/dev/null
git mv core engine && commit >/dev/null
mkdir -p core/src && echo y >core/src/new.rs
run "$SCRIPTS/path-check"
assert_rc 1
assert_contains "'core/src' matches no tracked file"

t "a dot in a glob is literal and unset settings are not checked"
setup
printf '# P\n- **Domain-logic paths:**\n  - `app/main.rs`\n  - `app/mainXrs`\n' >CLAUDE.md
commit >/dev/null
run "$SCRIPTS/path-check"
assert_rc 1
assert_contains "'app/mainXrs'"
assert_lacks "Human-only"

t "a missing CLAUDE.md is a usage error"
setup
commit >/dev/null
run "$SCRIPTS/path-check" --claude-md nope.md
assert_rc 2
