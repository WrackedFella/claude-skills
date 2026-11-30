---
name: wiki
description: Keep the project wiki current with the current diff - update or add onboarding docs where the change adds or alters a structure, pattern or convention a new developer needs. Decides "none needed" when nothing qualifies. Run after implementation and before review or a PR.
argument-hint: "[base-ref | fold]"
arguments: [base]
context: fork
model: sonnet
background: false
---

Bring the project's wiki in line with this diff. Never change code. With the argument
`fold`, follow *Fold* at the end instead.

1. **Find the wiki and its rules.** The project's `CLAUDE.md` names its docs directory.
   Without one, stop and report "no wiki configured". Read the wiki's index page and
   follow its sections and conventions; they override the defaults below.
2. **Find the base:** `$base` if given, else the project's base branch from its
   `CLAUDE.md`, else `origin/main`. Run `git merge-base <base> HEAD` as its own command and read the fork
   point from its output; then run `git diff <fork-point> --stat` and, for the files that
   matter, `git diff <fork-point> -- <path>` as separate commands, so uncommitted work is
   included. Use no `$(...)`, pipes, `&&`, `;` or `cd`; search with the Grep, Glob and Read
   tools (headless runs allow one plain command per Bash call and deny the rest).
3. **Decide whether the wiki needs a change.** The audience is a developer joining the
   project. A change qualifies when it adds or alters something they must know to work
   here:
   - a structure: a package or module boundary, data flow or lifecycle;
   - a pattern: an extension point, or the way a kind of thing is added;
   - a convention: naming, layout, error handling or a workflow rule;
   - a format or contract other code or people depend on (file formats, GPU layouts,
     wire contracts, schemas, commands).

   Bug fixes, internal refactors, tests and tuning usually don't qualify. Then check
   drift: does any existing page describe code this diff changed? A page that no
   longer matches the code is a bug, whether or not the change qualifies.
4. **Write.** A page the project's `CLAUDE.md` lists under `Wiki shared pages` is never
   edited here: many work items change it, so each edit would conflict with the next. Write
   a proposal instead (*Proposals*) and leave the page to the fold. Every other page is
   edited as below. Prefer updating an existing page over adding one. Default page types:
   explanation (how and why a part works), how-to (steps for one task), reference
   (look-up facts: formats, layouts, lists). One page, one type. Rules:
   - describe how the system is now, never how it got there; no changelogs, IDs, PRs
     or session references;
   - name types and modules and link the source path; don't paste code except what the
     source can't show (layouts, formats, invariants), and don't cite line numbers;
   - link ADRs for rationale rather than re-arguing it, and don't repeat what API docs
     (e.g. rustdoc, XML doc) or a package README already says;
   - number sections and cross-references per `engineering-standards` (Document numbering);
   - terse and impersonal; a diagram only where it explains faster than prose, in a
     text format that diffs.

   A new page also gets an entry in the wiki index. Fix any links the change breaks.

Write and edit every file with the Write and Edit tools, a proposal file included; never a
heredoc, `cat >`, `sed -i` or a script.

**Proposals.** One file per work item, `<docs directory>/_proposals/<work item ID>.md`
(the ID from the work item, else the branch name), rewritten when the item changes again.
For each shared page it changes, a block:

```
## <page path>
Section: <heading to change, or "after <heading>" for a new section>
<the replacement or new text, written exactly as it will read in the page>
```

A proposal states the page as it will be, under the rules above; it is never a diff or a
note about the change. The fold applies it, so it must make sense without the PR.

**Fold** (`/devflow:wiki fold`, run on a schedule, no diff): for each file in
`<docs directory>/_proposals/`, oldest first, apply each block to its page under the rules
above: replace the named section or insert the new one, keeping the page's order, numbering
and cross-references; where two proposals touch the same section, make the page say both.
Delete each proposal file once folded, and stop with the files unchanged if a block names a
page or section that does not exist (report it). Report `Docs: folded` with each page and
the proposals folded, or `Docs: none to fold`.

Report one of:

- `Docs: updated` with each page changed and one line on what changed; new pages
  listed separately as `new: <path> — purpose`, since the PR review approves them.
- `Docs: none needed` with a one-line reason.

Either report also lists each proposal file written, as `proposal: <path>`.
