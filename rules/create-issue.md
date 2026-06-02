---
description: How to write GitHub issues — title format, content, and type mapping
globs:
---

# Git Issue

## Title Format

```
<tag>: <short summary>
```

The tag mirrors the branch types in `git-branching.md` (`feat`, `fix`, `chore`, `docs`, `test`, `refactor`). Follow it with a short, specific summary of the issue.

Examples:

- `feat: add search filter`
- `fix: auth session leaks on sign-out`
- `chore: upgrade dependencies`

## Content

A GitHub issue should contain a detailed description of the bug, feature, or task. Include an implementation plan when possible.

## Language

GitHub issue bodies — and any agent-generated output that becomes an issue body (e.g., `/knu:issue-critic` rewrites) — are written entirely in English. Quoted UI strings (button labels, error messages, etc.) remain in their original language inside the surrounding English sentence.

Examples:

- Correct: The "소셜 네트워크 참여" button should navigate to the new feed.
- Correct: Tapping `signOut` clears the auth cookie.
- Wrong: "소셜 네트워크 참여" 버튼을 누르면 새 피드로 이동해야 합니다.

This applies even when the source issue is written in another language — the generated critique, rewrite, or filing is still English.

## Issue Type

GitHub issues have four types. Pick the type based on the branch tag:

| Branch tag              | Issue type |
| ----------------------- | ---------- |
| `fix`                   | Bug        |
| `feat`                  | Feature    |
| `refactor`              | Refactor   |
| `docs`, `test`, `chore` | Task       |
