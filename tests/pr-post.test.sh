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
      if [[ -s ${FAIL5XX:-/dev/null} && $(<"$FAIL5XX") -gt 0 ]]; then
        echo $(($(<"$FAIL5XX") - 1)) >"$FAIL5XX"
        echo "gh: Server Error (HTTP 502)" >&2; return 1
      fi
      [[ -z $REFUSE || $(jq -r .event "$f") == COMMENT ]] && echo '{"id":30,"user":{"login":"bot[bot]"}}'
      [[ -z $REFUSE || $(jq -r .event "$f") == COMMENT ]] ;;
    "api repos/o/r/pulls/9/reviews?per_page=100")
      jq -cn '[{id:10,state:"CHANGES_REQUESTED",user:{login:"bot[bot]"}},{id:11,state:"CHANGES_REQUESTED",user:{login:"bot[bot]"}},
        {id:12,state:"CHANGES_REQUESTED",user:{login:"person"}},{id:13,state:"APPROVED",user:{login:"bot[bot]"}}]' ;;
    "api -X PUT repos/o/r/pulls/9/reviews/"*"/dismissals "*) echo "DISMISS ${4##*/reviews/}" | sed 's#/dismissals.*##' >>"$POSTS" ;;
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

t "an approving verdict dismisses the poster's earlier changes requests"
: >"$POSTS"
jq -n '{event:"APPROVE", commit_id:"abc", body:"Verdict: approve\nRoute: none\nSign-off: agent\nRound: 2", comments:[]}' >"$dir/review.json"
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 0
[[ $(cat "$POSTS") == $'POST APPROVE\nDISMISS 10\nDISMISS 11' ]] || _fail "log: $(cat "$POSTS")"

t "a rejecting verdict dismisses nothing"
: >"$POSTS"; review REQUEST_CHANGES fix
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
[[ $(cat "$POSTS") == "POST REQUEST_CHANGES" ]] || _fail "log: $(cat "$POSTS")"

export PR_POST_BACKOFF="0 0"

t "a forge 5xx is retried and the review posts"
: >"$POSTS"; review REQUEST_CHANGES fix; export FAIL5XX=$dir/fail; echo 2 >"$FAIL5XX"
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
assert_rc 0
[[ $(cat "$POSTS") == $'POST REQUEST_CHANGES\nPOST REQUEST_CHANGES\nPOST REQUEST_CHANGES' ]] || _fail "log: $(cat "$POSTS")"

t "a persistent 5xx keeps the review in the log and summary, exits 1 and does not downgrade"
: >"$POSTS"; echo 99 >"$dir/fail"; export FAIL5XX=$dir/fail GITHUB_STEP_SUMMARY="$dir/summary.md"
run "$SCRIPTS/pr-post" 9 "$dir/review.json"
unset FAIL5XX GITHUB_STEP_SUMMARY
assert_rc 1
assert_err_contains "Verdict: reject"
[[ $(cat "$POSTS") == $'POST REQUEST_CHANGES\nPOST REQUEST_CHANGES\nPOST REQUEST_CHANGES' ]] || _fail "log: $(cat "$POSTS")"
grep -q "Unposted review of #9" "$dir/summary.md" || _fail "no summary"
