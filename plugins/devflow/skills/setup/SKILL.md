---
name: setup
description: Set up devflow's baseline in a new or existing repository - the CLAUDE.md devflow section, a read-only permission list with secret deny rules, the gate Stop hook, a per-file format hook, CODEOWNERS on the human-only paths, a PR template, a wiki index, planning standards and, for .NET, build, NuGet and warning-baseline settings. Asks one question at a time; never overwrites without showing the diff. Interactive only.
argument-hint: ""
disable-model-invocation: true
---

Set up devflow's baseline in the repository at the current directory. Why each item
exists is in decision D0065 and the [project contract](../../../../wiki/project-contract.md).

Rules for the whole run:

- **Interactive only.** If this session cannot ask the user questions (a `claude -p` run,
  `CI` or `GITHUB_ACTIONS` set), stop with: "devflow:setup is interactive; run it in a
  session." Do nothing else.
- **Ask one question at a time,** each with a proposed default the user can accept as is.
  A detected value is a proposed default, never written without the user seeing it.
- **Never overwrite.** Every write goes through *Writing a file* below.
- **Never commit, push, or change GitHub settings or anything outside the repository.**
  Read-only `gh` and `git` calls are fine. Print what a person must do instead.
- Templates are in `${CLAUDE_PLUGIN_ROOT}/skills/setup/templates/`. Fill each
  `{{placeholder}}` from the answers; templates hold no logic. Write each rendered
  template to a scratch file outside the repository first.
- Helpers: `${CLAUDE_PLUGIN_ROOT}/scripts/setup-files` and
  `${CLAUDE_PLUGIN_ROOT}/scripts/claude-setting` (usage: `--help`). Both need bash, git
  and jq.

## 1. Detect

Read, without asking:

- **Stacks:** Rust when a `Cargo.toml` exists outside `target/`; .NET when a `*.csproj`,
  `*.fsproj`, `*.sln` or `*.slnx` exists outside `bin/` and `obj/`. Neither: say setup's
  templates cover Rust and .NET, and continue with the language-neutral items only.
- **Remote:** `git remote get-url origin`, parsed as a GitHub `owner/repo`. Another host:
  say setup writes GitHub forms (CODEOWNERS, the PR template) and ask whether to continue
  with the rest.
- **Branches:** the remote default (`git symbolic-ref refs/remotes/origin/HEAD`), and
  whether `dev`, `develop` and `main` exist on the remote.
- **Existing setup:** `CLAUDE.md` and its `## devflow` section (read each setting with
  `claude-setting value`), `.claude/settings.json`, `.claude/devflow-setup.json`, and each
  target file in step 4.
- **CI:** `.github/workflows/*.yml`, for the test command the gate should match.
- **Owner:** `gh repo view --json owner,nameWithOwner` when `gh` is signed in, for the
  default code owner. When it is not, say so once and ask.

## 2. Ask the contract

Ask in this order, one question per message, skipping any setting the existing
`## devflow` section already holds (report those as kept):

1. **Base branch:** default `dev` or `develop` when one exists, else the remote default.
2. **Gate command:** it must exit non-zero on failure. When CI runs a different test
   command, show both and ask which.
   - Rust: `cargo fmt --all --check && cargo clippy --all-targets -- -D warnings && cargo test`,
     or the project's task runner recipe (`just check`) when one wraps these.
   - .NET: `dotnet build <sln> && dotnet test <sln> --no-build --filter "Category!=Integration"`;
     build first, because `dotnet test` on a solution with no test project compiles nothing
     and passes on a compile error. Offer `dotnet format <sln> --verify-no-changes` as a
     first step (`dotnet-standards`: formatting is checked, not just applied).
3. **Mutation command:** Rust: `cargo mutants` scoped to the domain-logic crates
   (`cargo mutants --package <crate>`), or the task runner recipe that wraps it
   (`just mutants`); .NET: `dotnet stryker --since:<base branch>`
   (`dotnet-standards`, mutation testing in diff mode).
4. **Domain-logic paths:** propose crates or projects named `*core*`, `*domain*`,
   `*rules*`, `src/domain/**`; confirm each. At least one is required. Each must match a
   tracked file (`git ls-files -- <glob>`); a glob matching none is rejected.
5. **Docs directory:** default `wiki/` when it exists, else unset.
6. **Planning standards:** default: write `docs/planning-standards.md` (step 4, item 10),
   with an ID prefix (default the repository name's initials, upper case) and a drafts
   path; or name an existing file.
7. **Standards:** `engineering-standards`, plus `rust-standards` and `dotnet-standards`
   for the stacks found, plus `azure-standards` when `*.bicep` or `host.json` exists.
8. **Review points:** `Card review`, `Estimate review` and `Domain-test review`, each
   `required`. Say why: start strict and relax one only after runs show it is safe.
9. **Human-only paths:** propose the list in step 5 for the files that exist or will be
   written.
10. **Security paths:** default none; propose folders holding authentication, payment or
    tenant-isolation code when their names say so.
11. **Code owner:** a user or team for CODEOWNERS (`@owner` or `@org/team`); default the
    repository owner.
12. **.NET only, NuGet feed:** a private feed's name and URL, and its package prefixes
    (`Company.*`). Show an existing `nuget.config`'s sources as context. "None" means
    everything maps to nuget.org.

## 3. Show the plan

One table: each item in step 4, its target, the action (write, propose, or skipped for
this stack), and its state from `setup-files check <target> <rendered>`:

| State | Meaning | What happens |
|---|---|---|
| `missing` | no file | written on the plan's approval (write items) or its own yes (propose items) |
| `identical` | equals the rendered template | nothing |
| `untouched` | as setup last wrote it; the template moved | update offered with the diff |
| `edited` | changed by the team since setup wrote it | diff shown; keep, merge or replace |
| `foreign` | exists, setup never wrote it | diff shown; keep, merge or replace |

Ask once: "Write the new files?" Then take each `untouched`, `edited` and `foreign` file
and each propose item on its own.

## Writing a file

- Show `git diff --no-index -- <target> <rendered>` for any file that exists.
- **Keep:** leave it. **Replace:** copy the rendered file over it. **Merge:** for JSON,
  write `setup-files merge-json <target> <rendered>` (adds entries, never removes or
  changes the team's); for text, add only the template's missing lines or sections and
  show the result before writing.
- After every write or merge, run `setup-files record <target> <template-name>` so the
  manifest (`.claude/devflow-setup.json`) holds what setup wrote. `CLAUDE.md` is not
  recorded; it is compared setting by setting.

## 4. The items

1. **`CLAUDE.md` `## devflow` section** (write). Template `claude-md-devflow.md`. Drop the
   lines of settings the user left unset rather than writing them empty. An existing
   section: add only the missing settings, and report settings whose value differs from
   what you detected (a gate that no longer matches CI) without changing them. No
   `CLAUDE.md`: write a title and this section, and suggest the built-in `/init`
   afterwards for the codebase description.
2. **`.claude/settings.json`** (write). `settings.json`, merged with `settings.rust.json`
   and `settings.dotnet.json` for the stacks found (`setup-files merge-json`), plus
   `Bash(<gate command>)` and `Bash(<mutation command> *)` when they are task runner
   recipes. Tell the user: the allow list is read-only and gate commands only; there is
   deliberately no `git branch *` (it allows `-D`), no `gh pr merge` and no `gh api`;
   `**/.env*` also blocks `.env.example` (rename it `env.example`); these rules are
   defense in depth, and code-owner review in step 5 is the control.
3. **Gate Stop hook.** Nothing to copy: devflow's own `Stop` hook (`scripts/gate-hook`)
   runs it when `CLAUDE.md` sets `Stop gate:` to `on`, which item 1 writes. It reads
   `Gate command` from `CLAUDE.md` at run time, skips when no source file changed, and
   lets a second stop through.
4. **Format hook** (propose). `hooks/format.sh` to `.claude/hooks/format.sh` (executable),
   and `settings.format-hook.json` merged into `.claude/settings.json`. Before asking, time
   it on one source file and give the time. Rust: `rustfmt` with the edition from
   `Cargo.toml`; C#: CSharpier when `.csharpierrc*` exists or `.config/dotnet-tools.json`
   lists it, else `dotnet format whitespace --folder`.
5. **`.gitignore`** (write). Append the lines of `gitignore-lines` for the stacks found
   that are missing; show them.
6. **`.github/CODEOWNERS`** (propose). Template `CODEOWNERS`, one line per human-only
   path with the code owner from question 11 (`/CLAUDE.md @owner`). An existing file:
   add only the missing paths.
7. **`.github/pull_request_template.md`** (propose). Template `pull_request_template.md`.
   GitHub uses it as the default description of PRs opened in the web UI; devflow's `ship`
   writes its own.
8. **.NET: `Directory.Build.props`** (propose). Template `dotnet/Directory.Build.props`.
   Before proposing, collect the baseline: `dotnet build <sln> -p:TreatWarningsAsErrors=false
   -p:Nullable=enable -p:NuGetAudit=true -p:NuGetAuditMode=all -p:NuGetAuditLevel=moderate
   -v:q -clp:NoSummary`, saved to a scratch log, then `setup-files warning-ids <log>`. Show
   the count. `NU1901` to `NU1904` (audit) never go in the baseline: list them as packages
   to upgrade before `TreatWarningsAsErrors` lands, and say the build stays red until they
   are fixed. An existing file: merge the properties it lacks.
9. **.NET: `nuget.config` and `.editorconfig` baseline** (propose each).
   `dotnet/nuget.config` with the feed from question 12 (`<package pattern="Prefix.*" />`
   per prefix), or `dotnet/nuget.nugetorg-only.config`; after writing, run `dotnet
   restore`, and on failure restore the previous file and report. Then append
   `dotnet/editorconfig-section` with one `dotnet_diagnostic.<ID>.severity = suggestion`
   line per non-`NU` ID from item 8, sorted. A repository with no `.editorconfig` gets
   `root = true` as the file's first line. Say it is the one solution-wide severity
   exception `dotnet-standards` allows, and that it only shrinks.
10. **Planning standards** (propose, when question 6 chose it). Template
    `planning-standards.md`.
11. **Wiki index** (propose, only when a docs directory is set and has no `README.md`).
    Template `wiki-README.md.tmpl`, written as `<docs directory>/README.md` (the `.tmpl`
    suffix keeps its target-relative links out of this repository's link check).
12. **Manifest** (write). `.claude/devflow-setup.json`, kept by `setup-files record`.

## 5. Human-only paths

The paths, where they exist or were written: `/.claude/`, `/CLAUDE.md`, `/.github/`;
Rust: `/Cargo.toml` (workspace root), `/rust-toolchain.toml`, `/.cargo/`, `/deny.toml`,
`/clippy.toml`, `/rustfmt.toml`, `/justfile`; .NET: `/Directory.Build.props`,
`/Directory.Packages.props`, `/.editorconfig`, `/nuget.config`,
`/.config/dotnet-tools.json`, `/global.json`; the planning standards file.

Write them as the `Human-only paths` setting (item 1) and as CODEOWNERS lines (item 6).
Then print what a person must do on GitHub, without doing it: in the base branch's
ruleset or branch protection, require a pull request with code-owner review, and make
sure an agent's own approval cannot satisfy it (agents act as the developer locally, so
the reviewer must be someone else).

## 6. Verify

Run each check and report it as passed or failed, with output for a failure:

1. Every JSON file written or merged parses (`jq . <file>`).
2. `claude-setting value "Gate command"` and `claude-setting value "Stop gate"` read back
   what item 1 wrote.
3. `${CLAUDE_PLUGIN_ROOT}/scripts/path-check` passes: every domain-logic, human-only and
   security glob matches a tracked file (a file setup just wrote counts once it is added).
4. The gate hook: `echo '{"stop_hook_active": true}' | ${CLAUDE_PLUGIN_ROOT}/scripts/gate-hook`
   exits 0, and with no source change it exits 0 without running the gate.
5. The format hook (when written): run on one unchanged source file, `git diff` stays
   empty.
6. The gate command, once. A red gate is reported, not fixed: the Stop hook will block
   every stop that changes source until it is green, so offer to set `Stop gate` to `off`
   until then.
7. .NET: `dotnet restore` succeeds (after item 9).

## 7. Report

At most about 20 lines: files written, merged, kept and skipped; the checks; and what a
person must do:

- require code-owner review on the base branch (step 5);
- each collaborator runs `claude plugin install devflow@claude-skills --scope project`
  once;
- review the diff and commit it: setup commits nothing.
