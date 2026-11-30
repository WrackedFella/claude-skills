---
name: comment-audit
description: Audit and tighten the code comments added or changed in the current diff, removing narration, history, settled decisions and ephemeral references. Run after implementation and before review or a PR.
argument-hint: "[base-ref]"
arguments: [base]
context: fork
model: sonnet
background: false
---

Audit only the comments added or changed in this diff. Never change code.

1. Find the base: use `$base` if given, else the project's base branch from its
   `CLAUDE.md`, else `origin/main`. Run `git merge-base <base> HEAD` as its own command
   and read the fork point from its output; then run `git diff <fork-point> -U0` as the
   next command, so uncommitted work is included. Read the diff itself for added comment
   lines; do not pipe it through `grep`, `head` or `tail`, and use no `$(...)`, `&&`, `;`
   or `cd` (headless runs allow one plain command per Bash call and deny the rest).
2. Run `${CLAUDE_PLUGIN_ROOT}/scripts/comment-refs --base <base>` as its own command.
   Each `<file>:<line>` it prints is an added comment that names an issue, a PR or a
   planning ID: remove the reference in step 4 (or the whole comment when nothing else in
   it earns its place). Exit 0 means none; exit 2 means it found no merge base, which you
   report. It reads C-family sources only, so still read the diff for the rest.
3. For each added or modified comment line (including `///` and `//!` docs):

   **Keep** it only if it carries information the code cannot:
   - why the code is shaped this way: a constraint, invariant, tradeoff, workaround
     or gotcha;
   - API doc comments in the project's language (e.g. rustdoc, XML doc, JSDoc)
     stating an item's contract for its callers (behavior, errors, panics,
     invariants). A doc summary that only restates the signature is tightened into
     that contract, never deleted: the doc comment itself may be required by an
     analyzer or a public API;
   - a canonical reference link (a spec, an RFC, a vendor's documented behavior), or a
     cross-reference to a file or section in the same repository;
   - the justification on an analyzer or lint suppression (`#[allow(...)]` with its
     reason, `#pragma warning disable` with a reason comment,
     `[SuppressMessage(..., Justification = "...")]`) and `// SAFETY:` on `unsafe`
     (always keep).

   **Delete** it if it:
   - narrates what the code does or restates a name or signature;
   - records history: what it used to be, what changed, what was tried;
   - records a settled decision or alternatives considered (that belongs in an ADR
     or the work item); a one-line reason for code that would otherwise look wrong
     is a "why" and stays;
   - references work-item IDs, phases, PRs, issues or sessions;
   - duplicates documentation that exists elsewhere.

   **Tighten** survivors to the fewest words that keep the "why".

   **Flag, don't edit:** `TODO`, `FIXME`, `HACK`, `XXX`, and any comment you are unsure
   about.
4. Edit the files with the Edit tool (never `sed -i`, a script or a heredoc). Then run the
   project's formatter as its own command so the diff stays clean.

Report counts (removed / tightened / flagged) and list each flagged comment as
`file:line — reason`.
