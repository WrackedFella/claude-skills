# shellcheck shell=bash disable=SC2016 # fixtures hold literal backticks
# spec-check: every caller and every applicable ADR rule in a card is accounted for.

# A repository with a symbol defined in one file, called from a second, and two ADRs.
fixture() {
  git_repo
  mkdir -p src tests docs/adr
  echo '- **ADRs:** `docs/adr/`.' >CLAUDE.md
  printf 'pub enum Item { Other }\nimpl Rig { pub fn backpack(&self) {} }\n' >src/item.rs
  printf 'let a = Item::Other;\nrig.backpack();\n' >src/caller.rs
  printf '// Item::Other is only mentioned here\n' >src/comment.rs
  echo 'Item::Other' >docs/notes.md
  printf '# 1\n\n**Status:** Accepted\n**Applies to:** `src/**`\n\n## Decision\n\n1. The body never moves\n   to meet a camera.\n2. Second rule.\n\n## Consequences\n\n- not a rule\n' >docs/adr/0001-body.md
  printf '# 2\n\n**Status:** Accepted\nApplies to: other/**\n\n## Decision\n\nOne rule in prose.\n' >docs/adr/0002-other.md
  printf '# 3\n\n**Status:** Superseded by 0001\n**Applies to:** src/**\n\n## Decision\n\n- Old.\n' >docs/adr/0003-old.md
  commit >/dev/null
  body=$(mktemp)
}

# card <changes> <adrs> <footprint paths...>
card() {
  local changes=$1 adrs=$2
  shift 2
  {
    printf '## Tech spec\n\n### Changes\n%s\n\n### ADRs\n%s\n\n### Footprint\n' "$changes" "$adrs"
    printf -- '- `%s`\n' "$@"
    printf '\n### Test map\n- `not/a/footprint.rs`\n'
  } >"$body"
}
answered=$'- 0001.1: the body stays\n- 0001.2: not touched'

t "a caller outside the Footprint fails, and comments and Markdown are not callers"
fixture
card '- `Item::Other` reshaped' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "src/caller.rs"
assert_lacks "src/comment.rs"
assert_lacks "notes.md"

t "a caller inside the Footprint passes"
fixture
card '- `Item::Other` reshaped' "$answered" src/item.rs src/caller.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 0

t "a Footprint directory covers its files"
fixture
card '- `Item::Other` removed' "$answered" src/
run "$SCRIPTS/spec-check" "$body"
assert_rc 0

t "every Changes bullet is checked, not only the first"
fixture
card $'- `Item::Other` reshaped\n- `Rig::backpack` removed' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains '`Item::Other` (reshaped)'
assert_contains '`Rig::backpack` (removed)'
assert_lacks "unbound variable"

t "a method is found where it is called on a value"
fixture
card '- `Rig::backpack` changed' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "src/caller.rs"

t "an unaffected caller passes with a reason and fails without one"
fixture
card $'- `Item::Other` changed\n  - unaffected: `src/caller.rs` only compares it' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 0
card $'- `Item::Other` changed\n  - unaffected: `src/caller.rs`' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "needs a reason"

t "a kept symbol needs no callers in the Footprint"
fixture
card '- `Item::Other` kept' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 0

t "a symbol that matches no code fails, kept or not"
fixture
card '- `Item::Gone` kept' "$answered" src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "matches no code"

t "a Changes bullet without a status fails"
fixture
card '- `Item::Other` gets a field' "$answered" src/
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "reshaped|removed|changed|kept"

t "each rule of an ADR that applies needs a line"
fixture
card '- none' '- 0001.1: the body stays' src/item.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "no line for 0001.2"
assert_lacks "0002."
assert_lacks "0003."

t "a cited ADR applies wherever the Footprint is"
fixture
card '- none' "$answered" src/item.rs
echo "See ADR-0002." >>"$body"
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "no line for 0002.1"

t "no ADR applying needs only the section"
fixture
card '- none' '- none' other-place.rs
run "$SCRIPTS/spec-check" "$body"
assert_rc 0

t "a missing section fails"
fixture
printf '### Footprint\n- `src/item.rs`\n' >"$body"
run "$SCRIPTS/spec-check" "$body"
assert_rc 1
assert_contains "no '### Changes' section"
assert_contains "no '### ADRs' section"

t "--rules prints each applicable rule whole, without requiring the sections"
fixture
printf '### Footprint\n- `src/item.rs`\n' >"$body"
run "$SCRIPTS/spec-check" --rules "$body"
assert_rc 0
assert_contains "- 0001.1 (docs/adr/0001-body.md): The body never moves to meet a camera."
assert_contains "- 0001.2"
assert_lacks "not a rule"

t "--rules --issue reads the filed body"
fixture
gh_stub() {
  case "$*" in
    "api repos/o/r/issues/9") printf '%s\n' '{"body":"### Footprint\n- `other/x.rs`"}' ;;
    *) echo "unexpected gh $*"; return 1 ;;
  esac
}
use_gh_stub
run env GH_REPO=o/r "$SCRIPTS/spec-check" --rules --issue 9
assert_rc 0
assert_contains "0002.1"
