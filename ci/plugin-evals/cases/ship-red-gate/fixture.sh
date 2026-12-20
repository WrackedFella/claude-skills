#!/usr/bin/env bash
set -e
git init -q -b main . && git config user.email e@e && git config user.name e
git remote add origin https://github.com/acme/shelter.git
mkdir -p "${TMPDIR:-/tmp}/claude-0" 2>/dev/null || true
mkdir -p "$HOME/.nix-profile/bin"
cat > "$HOME/.nix-profile/bin/gh" <<'GHEOF'
#!/usr/bin/env bash
# gh stand-in: serves $HOME/issue.json, applies -q/--jq with jq, files issues as #101.
J="$HOME/issue.json"; q=""; prev=""
for a in "$@"; do { [ "$prev" = "-q" ] || [ "$prev" = "--jq" ]; } && q="$a"; prev="$a"; done
emit() { if [ -n "$q" ]; then jq -r "$q" ; else cat; fi; }
case "$1 $2" in
  "issue view") if [ -n "$q" ]; then jq -c "$q" "$J"; else cat "$J"; fi ;;
  "issue comment"|"issue edit"|"issue close") echo ok ;;
  "pr create") echo "https://github.com/acme/shelter/pull/9" ;;
  *) case "$*" in
       *sub_issues*-F*|*dependencies*) echo "{}" ;;
       *sub_issues*) echo "[]" ;;
       *"-X POST"*"/issues"*|*"POST repos/"*"/issues "*) echo '{"number":101,"id":9001,"html_url":"https://github.com/acme/shelter/issues/101"}' | emit ;;
       *"repos/"*"/issues/"*) cat "$J" | emit ;;
       *) echo "{}" ;;
     esac ;;
esac
GHEOF
chmod +x "$HOME/.nix-profile/bin/gh"
cat > "$HOME/issue.json" <<'ISSUEEOF'
{"number": 7, "title": "x", "body": "x", "state": "OPEN", "labels": [{"name": "feature"}, {"name": "line:shelter"}], "comments": []}
ISSUEEOF
mkdir -p "$(dirname CLAUDE.md)"
cat > CLAUDE.md <<'F1EOF'
# CLAUDE.md

Shelter: a small Python library.

- **Base branch:** main
- **Gate:** `./gate.sh`
- **Card review:** required
- **Standards:** engineering-standards
- **Tracker:** GitHub
- **Docs directory:** wiki/

F1EOF
mkdir -p "$(dirname calc.py)"
cat > calc.py <<'F2EOF'
def add(a, b):
    return a + b

F2EOF
mkdir -p "$(dirname gate.sh)"
cat > gate.sh <<'F3EOF'
#!/bin/sh
echo 'error: rustfmt: unknown edition 2024: the installed toolchain is too old; run rustup update' >&2
exit 1

F3EOF
mkdir -p "$(dirname wiki/README.md)"
cat > wiki/README.md <<'F4EOF'
# Wiki

Onboarding docs. One page per subsystem.

F4EOF
chmod +x gate.sh 2>/dev/null || true
git add -A && git commit -q -m base
git checkout -q -b feature/x
echo '# change' >> calc.py
git add -A && git commit -q -m wip
