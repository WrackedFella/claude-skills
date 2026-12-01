# claude-skills

A Claude Code plugin marketplace. It currently ships one plugin, **devflow**: a
spec-driven, test-first workflow in which humans approve specs and merge, and
agents implement.

## Install

Per project (recommended, so every collaborator gets the same plugin), from the
project root:

```bash
claude plugin marketplace add WrackedFella/claude-skills --scope project
claude plugin install devflow@claude-skills --scope project
```

Commit the resulting `.claude/settings.json`. The marketplace tracks the default
branch and the plugin has no `version` field, so Claude Code versions it by commit and
every merge to `main` is an update. Set `"autoUpdate": true` on the marketplace entry to
pick updates up without running the commands below. To freeze a project, set `ref` on the
marketplace source to a commit.

A committed `enabledPlugins` entry turns the plugin on for collaborators but does not
download it; each collaborator runs `claude plugin install devflow@claude-skills --scope project`
once.

## Upgrading

A machine without `autoUpdate` pulls the latest `main` with:

```bash
claude plugin marketplace update claude-skills
claude plugin update devflow@claude-skills --scope project
```

Then restart the session.

### Cloud threads

Cloud sessions (Claude Code Projects) do not load plugins from a repository's
`.claude/settings.json`. Give each Project the plugin through its own settings or a
linked checkout of this repo, and refresh it from `main`.

## What's in devflow

Role skills: `business-analyst` (feature negotiation and acceptance criteria), `tech-lead` (tech spec, test map, ADRs), `refine` (unattended feature splitting) and `orchestrate` (one ready item to a PR). Delivery skills: `ship`, `publish` (file approved draft cards as issues), `respond` (address PR review feedback) and `pr-review` (adversarial PR review: approve or reject, routed to the fix loop or a person). `publish` and `pr-review` start only when typed; `orchestrate`, `refine` and `respond` stay model-invocable. `setup` (typed only) writes devflow's baseline into a new repository. Support skills: `comment-audit`, `wiki`, `sitrep`, `engineering-standards`, `rust-standards`, `dotnet-standards` and `azure-standards`. Agents: `builder`, `test-writer`, `implementer`, `test-critic`, `acceptance-reviewer`, `reviewer`, and the PR review's `defect-finder`, `design-critic`, `security-critic` and `refuter`. Details are in the [wiki](wiki/README.md), [skills](wiki/skills.md) and [agents](wiki/agents.md).

## Project contract

The plugin is project-agnostic: a project states its gate, mutation and base-branch settings, planning standards and review points in its `CLAUDE.md`, as described in the [project contract](wiki/project-contract.md). The optional GitHub Project board is described in [board](wiki/board.md).

## Releasing

`main` is the live plugin; changes integrate on `dev` and reach `main` in evaluated
batches ([D0079](docs/decisions/0079-devflow-changes-integrate-on-dev-and-release-in-batches.md)):

- **Changes** branch from `dev` and open a PR into `dev` (squash). A PR that changes a
  plugin area fills in `Attribution:` and `Overlaps with dev:` from the PR template; the
  `attribution` check fails until every unreleased change in the same area is named.
  Isolate an overlap: hold the PR for the next release, or give it its own eval set.
- **Releases**, about weekly and only when `dev` holds something new: run the `Release`
  workflow. It opens a PR from `release/<date>` into `main`; moho's eval queue scores it
  against `main`; merge it with a merge commit once the score is read.
- **Hotfixes**, only for live breakage (wrong code shipping, a security exposure, runs
  broadly failing): branch from `main`, label the PR `hotfix`, merge after CI and a smoke
  set, then merge the back-merge PR (`main` into `dev`, merge commit) the same day.

The `Release` and `Back-merge` workflows need the `RELEASE_TOKEN` secret (see
`release.yml`). Do not add a `version` to `plugin.json` or the marketplace entry: a set
`version` pins every consumer to the cached copy until the string changes, so commits stop
reaching them.

## Checks

`ci/check` runs the checks CI requires on every pull request: shellcheck, fixture tests
(`tests/run`), plugin validation, link checks and actionlint. It needs bash, git, jq and
`pip install -r ci/requirements.txt`. CI also labels each PR with its eval tier
([D0013](docs/decisions/0013-claude-skills-ci.md)).

## License

MIT; see [LICENSE](LICENSE).
