# shellcheck shell=bash
# setup-files: setup's file states, manifest, JSON merge and warning ids.

repo() { cd "$(mktemp -d)" || exit 1; }

t "check moves through missing, identical, untouched, edited and foreign"
repo
printf 'a\nb\n' >r1
run "$SCRIPTS/setup-files" check out.txt r1; assert_out missing
cp r1 out.txt
run "$SCRIPTS/setup-files" check out.txt r1; assert_out identical
run "$SCRIPTS/setup-files" record out.txt tpl.txt; assert_rc 0
printf 'a\nc\n' >r2
run "$SCRIPTS/setup-files" check out.txt r2; assert_out untouched
echo team >>out.txt
run "$SCRIPTS/setup-files" check out.txt r2; assert_out edited
echo other >foreign.txt
run "$SCRIPTS/setup-files" check foreign.txt r2; assert_out foreign

t "record writes a sorted manifest entry and CRLF is not an edit"
repo
printf 'x\n' >b.txt; printf 'y\n' >a.txt
run "$SCRIPTS/setup-files" record b.txt tb
run "$SCRIPTS/setup-files" record a.txt ta
[[ $(jq -c '.files | keys' .claude/devflow-setup.json) == '["a.txt","b.txt"]' ]] || _fail "keys: $(cat .claude/devflow-setup.json)"
[[ $(jq -r '.files["a.txt"].template' .claude/devflow-setup.json) == ta ]] || _fail "template not recorded"
printf 'y\r\n' >a.txt; printf 'z\n' >r
run "$SCRIPTS/setup-files" check a.txt r; assert_out untouched

t "merge-json adds entries and never changes the team's"
repo
echo '{"permissions":{"allow":["Bash(git log *)","Bash(x)"]},"model":"team","hooks":{"Stop":[1]}}' >cur.json
echo '{"permissions":{"allow":["Bash(git log *)","Bash(git diff *)"],"deny":["Read(**/.env*)"]},"model":"tpl"}' >new.json
run "$SCRIPTS/setup-files" merge-json cur.json new.json
assert_rc 0
assert_json '.permissions.allow' '["Bash(git log *)","Bash(x)","Bash(git diff *)"]'
assert_json '.permissions.deny' '["Read(**/.env*)"]'
assert_json '.model' '"team"'
assert_json '.hooks.Stop' '[1]'

t "warning-ids lists distinct .NET warning ids"
repo
printf 'a.cs(1,2): warning CS8618: x\nb.cs(3,4): warning CA1062: y\nc.cs: warning CS8618: z\nwarning NU1903: pkg\nerror CS0103: no\n' >build.log
run "$SCRIPTS/setup-files" warning-ids build.log
assert_out $'CA1062\nCS8618\nNU1903'

t "usage errors exit 2"
repo
run "$SCRIPTS/setup-files" check only-one; assert_rc 2
run "$SCRIPTS/setup-files" merge-json missing.json missing2.json; assert_rc 2
