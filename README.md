# knu — Claude Code workflow plugin

A Claude Code plugin packaging Keunwoo's reusable issue → branch → commit → PR →
review → merge workflow as slash commands. The plugin name (`knu`) is the
slash-command namespace, so every command is invoked as `/knu:<command>`.

The commands are repo-agnostic: they auto-detect the current GitHub repo via
`gh`, and read a small per-repo config file (`.claude/knu.json`) for anything
that can't be derived — chiefly the **base branch** and optional labels.

## Commands

| Command            | What it does                                                  |
| ------------------ | ------------------------------------------------------------- |
| `/knu:init`        | Connect this repo — write `.claude/knu.json` (base branch, labels). |
| `/knu:doctor`      | Check prerequisites: `gh`, auth, repo connection, `jq`, config. |
| `/knu:action`      | Read a failing GitHub Actions run, diagnose, fix.             |
| `/knu:commit`      | Commit staged + unstaged changes with a good message.         |
| `/knu:issue-critic`| Critique a GitHub issue and refine it via Q&A.                |
| `/knu:issue-work`  | Read an issue and produce an implementation plan + branch.    |
| `/knu:merge`       | Merge the current branch's PR, clean up the branch.           |
| `/knu:pr`          | Commit, push, open a PR.                                       |
| `/knu:pr-review`   | Verify a PR/branch against its issue's acceptance criteria.   |

## Install in any repo

```
/plugin marketplace add <git-url-or-owner/repo of this plugin>
/plugin install knu@knu
```

(`knu@knu` = plugin `knu` from marketplace `knu`.) Restart the session, then:

```
/knu:doctor   # check gh / auth / repo / jq
/knu:init     # write .claude/knu.json for this repo
```

## Configuration — `.claude/knu.json`

`/knu:init` writes this file at the repo root; the scripts read it via `jq`.
Every field is optional and has a fallback, so the commands also work with no
config (base branch = the repo's default branch, no labels).

```json
{
  "baseBranch": "main",
  "prLabel": "",
  "issueLabels": { "refined": "" }
}
```

- **`baseBranch`** — the integration branch feature branches start from and
  target. Defaults to the repo's default branch (`gh repo view`). Set this when
  your repo integrates into a non-default branch (e.g. `develop`, `staging`).
- **`prLabel`** — label automatically added to PRs opened by `/knu:pr`. Empty =
  no labelling.
- **`issueLabels.refined`** — label `/knu:issue-critic` applies when it writes a
  refined issue back. Empty = no labelling.

## Requirements

- [`gh`](https://cli.github.com/) installed and authenticated (`gh auth login`).
- `jq` installed (the scripts parse JSON with it).
- Run inside a git repo with a GitHub remote.

`/knu:doctor` verifies all of the above.

## Conventions (bundled rules)

The commands cite three general convention files under `rules/`, referenced at
runtime via `${CLAUDE_PLUGIN_ROOT}/rules/`:

- `git-branching.md` — `<type>/<issue>-<desc>` branch naming, merge strategy.
- `create-issue.md` — issue title format, content, English-body rule.
- `coding-guidelines.md` — readability, reuse, comments, tests.

These are stack-agnostic. Your repo's own `CLAUDE.md` / `.claude/rules/` take
precedence where they overlap — `/knu:issue-critic` and `/knu:pr-review` read
the consuming repo's conventions too.

## Layout

```
.claude-plugin/
  plugin.json        # name = "knu" = the /knu: prefix
  marketplace.json   # makes it installable via /plugin marketplace add
commands/            # the /knu:<name> commands
rules/               # general convention files the commands cite
scripts/             # helpers the commands shell out to
  lib/config.sh      # shared config resolver (reads .claude/knu.json)
```
