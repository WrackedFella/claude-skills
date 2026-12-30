# D0119 A script checks each card for callers and ADR rules before the build

- **Status:** Accepted, 2026-12-29 (this PR)
- **Decision:** A card carries `Changes` (existing symbols it touches) and `ADRs` (one line
  per Decision rule of each ADR that applies). `scripts/spec-check` fails a card that
  leaves a caller or a rule unaccounted for, and `card publish` runs it. An ADR applies
  when the card cites it or its `Applies to:` globs overlap the Footprint. Orchestrate
  intake only lists the matched rules to both critics, so cards filed before the check
  run as before.
- **Why a script:** the Tech Lead was already told to check callers and apply ADRs, with
  no required output, so a skipped check was invisible. A required answer and a
  deterministic check make the skip fail.
- **Why paths, not citations:** the card that broke ADR-0046 cited only another ADR, and
  matching ADR text by module name pulled in 5 to 17 ADRs.
- **Why it does not gate the run:** filed and queued cards have neither section; a run
  gate would pause every one of them.
- **Evidence:** 8 moho FPS specs checked before build held 4 caller or pinned-test
  problems and 4 ADR problems; #1156 broke ADR-0046 rule 1 past intake and two review
  rounds (S111). With `Applies to:` lines on 48 moho ADRs, the check asks for ADR-0046 on
  #1156 and #1362, and lists 7 to 50 rule lines on 30 cards (13 of them over 20).
- **Not shown:** that answers come out right. Writing a line against a rule's own words
  makes a miss harder; that is judgment until an eval or live runs test it.
- **Reopen when:** a review rejects a caller or ADR miss the check passed; or authors
  answer rule lines by rote, which argues for narrower globs or fewer rules.
