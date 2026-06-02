---
description: Git branching conventions, naming rules, and merge strategy
globs:
---

# Git Branching

## Branch Naming

```
<type>/<issue-number>-<short-description>
```

| Type       | Purpose                                |
| ---------- | -------------------------------------- |
| `feat`     | New features                           |
| `fix`      | Bug fixes                              |
| `test`     | Adding or updating tests               |
| `docs`     | Documentation only                     |
| `refactor` | Code restructuring, no behavior change |
| `chore`    | Build, CI, deps, config                |

Examples: `feat/142-search-filter`, `fix/201-auth-session-leak`, `chore/160-upgrade-deps`

## Rules

- Always branch from the **base branch** and target it for PRs. The base branch is the repo's integration branch — `main` by default, configurable via `/knu:init` (see `.claude/knu.json`).
- Issue number is required in the branch name
- Lowercase and hyphens only — no underscores, no extra slashes in the description
- Keep the description to 3–5 words
- One concern per branch — do not mix types (e.g., feat + refactor)

## Merge Strategy

- **Squash merge** for `feat`, `fix`, `chore` — keeps base-branch history clean
- **Regular merge or rebase** for `docs`, `test` — preserves commit granularity
