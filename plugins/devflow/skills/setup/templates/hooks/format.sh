#!/usr/bin/env bash
# PostToolUse hook: format the one file an edit touched, so diffs stay formatted.
# Rust: rustfmt with the edition from Cargo.toml (rustfmt.toml still applies). C#: CSharpier
# when the repository uses it, else `dotnet format whitespace` in folder mode, which needs
# no solution load. Exit 2 hands a formatter failure (usually a syntax error) to the model.
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file && -f $file ]] || exit 0
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

case $file in
  *.rs)
    edition=$(grep -m1 -oE '^edition[[:space:]]*=[[:space:]]*"[0-9]{4}"' Cargo.toml 2>/dev/null | grep -oE '[0-9]{4}')
    output=$(rustfmt --edition "${edition:-2021}" "$file" 2>&1)
    ;;
  *.cs)
    if compgen -G '.csharpierrc*' >/dev/null || grep -qs csharpier .config/dotnet-tools.json; then
      output=$(dotnet csharpier format "$file" 2>&1)
    else
      output=$(dotnet format whitespace . --folder --include "$file" 2>&1)
    fi
    ;;
  *) exit 0 ;;
esac
status=$?

if ((status != 0)); then
  echo "Formatting $file failed (syntax error?):" >&2
  tail -n 20 <<<"$output" >&2
  exit 2
fi
exit 0
