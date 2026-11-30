# shellcheck shell=bash disable=SC2016,SC2034 # fixtures hold literal JSON; stub reads globals
# pr-post: posts a saved review for the reviewed head, with a fresh token's gh.

export GITHUB_REPOSITORY=o/r
dir=$(mktemp -d)
export HEAD_NOW=abc REFUSE=""
review() { # review <event> <route>
  jq -n --arg e "$1" --arg r "$2" '{event:$e, commit_id:"abc", body:("Verdict: reject\nRoute: "+$r+"\nSign-off: human\nRound: 1"), comments:[]}' >"$dir/review.json"
}
gh_stub() {
  case "$*" in
    "api repos/o/r/pulls/9") jq -cn --arg h "$HEAD_NOW" '{head:{sha:$h}}' ;;
    "api repos/o/r/pulls/9/reviews --input "*)
      f=${*: -1}
      echo "POST $(jq -r .event "$f")" >>"$POSTS"
      [[ -z $REFUSE || $(jq -r .event "$f") == COMMENT ]] ;;
    "api repos/o/r/issues/9/labels -f labels[]=needs-human") echo "LABEL" >>"$POSTS" ;;
    *) echo "unexpected gh $*"; return 1 ;;
  esac
}
use_gh_stub
POSTS=$(mktemp); export POSTS

t "a review for the current head is posted as written"
review REQUEST_CHANGES fix
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 0
[[ $(cat "$POSTS") == "POST REQUEST_CHANGES" ]] || _fail "log: $(cat "$POSTS")"

t "Route human also labels the PR needs-human"
: >"$POSTS"; review REQUEST_CHANGES human
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 0
[[ $(cat "$POSTS") == $'POST REQUEST_CHANGES\nLABEL' ]] || _fail "log: $(cat "$POSTS")"

t "a moved head posts nothing and exits 3"
: >"$POSTS"; review REQUEST_CHANGES fix; export HEAD_NOW=def
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 3
assert_err_contains "stale"
[[ ! -s $POSTS ]] || _fail "posted: $(cat "$POSTS")"
export HEAD_NOW=abc

t "a refused request-changes is retried once as a comment"
: >"$POSTS"; export REFUSE=1
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 0
[[ $(cat "$POSTS") == $'POST REQUEST_CHANGES\nPOST COMMENT' ]] || _fail "log: $(cat "$POSTS")"
export REFUSE=""

t "a file that is not a review is rejected"
echo '{"event":"COMMENT","commit_id":"abc","body":"hello"}' >"$dir/review.json"
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 1
assert_err_contains "not a review"
