# shellcheck shell=bash
# setup's format hook template: formats only the edited Rust or C# file.

hook="$REPO/plugins/devflow/skills/setup/templates/hooks/format.sh"
fmt() { run bash -c '"$1" <<<"$2"' _ "$hook" "$(jq -cn --arg f "$1" '{tool_input:{file_path:$f}}')"; }

t "a file of another type, or a missing file, is left alone"
cd "$(mktemp -d)" || exit 1
echo '# x' >notes.md
export CLAUDE_PROJECT_DIR=$PWD
fmt "$PWD/notes.md"; assert_rc 0; assert_out ""
fmt "$PWD/gone.rs"; assert_rc 0

t "a Rust file goes to rustfmt with the Cargo.toml edition, and a failure blocks"
cd "$(mktemp -d)" || exit 1
mkdir bin
printf '#!/usr/bin/env bash\necho "$@" >"%s/args"\nexit 1\n' "$PWD" >bin/rustfmt
chmod +x bin/rustfmt
printf '[package]\nname = "x"\nedition = "2024"\n' >Cargo.toml
echo 'fn a(){}' >lib.rs
export CLAUDE_PROJECT_DIR=$PWD
PATH="$PWD/bin:$PATH" fmt "$PWD/lib.rs"
assert_rc 2
assert_err_contains "Formatting"
[[ $(cat args) == "--edition 2024 "*/lib.rs ]] || _fail "rustfmt args: $(cat args)"
