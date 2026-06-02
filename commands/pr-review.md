---
description: Verify a PR (or current branch) against its originating issue's acceptance criteria.
argument-hint: [pr-number] [--autonomous]
---

Verify that the code in a PR (or the current local branch) actually delivers what its originating GitHub issue asked for.

This is an **AC-compliance** check, not a code-quality check. Coding-guideline adherence is handled separately (e.g. `/code-review`) — do not duplicate that work here.

`$ARGUMENTS` is `[pr-number]` optionally followed by `--autonomous`. Parse it:

- `PR_NUMBER` — the first whitespace-separated token if it is purely numeric, else empty.
- `AUTONOMOUS` — true if `--autonomous` appears anywhere in `$ARGUMENTS`.

## Steps

### 1. Locate the diff and source PR

- **`PR_NUMBER` given:**

  ```bash
  gh pr view "$PR_NUMBER" --json number,title,body,headRefName
  gh pr diff "$PR_NUMBER"
  ```

  `gh pr diff` is authoritative against the PR head SHA on GitHub.

- **No arg:** try to find an open PR for the current branch:

  ```bash
  gh pr view --json number,title,body,headRefName
  ```

  - If a PR exists → use `gh pr diff` against that PR.
  - If no PR exists → fall back to the local working tree, diffing against the base branch (the repo's default branch, or `.claude/knu.json` `baseBranch`):

    ```bash
    git diff "$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)...HEAD"
    ```

    Use the **current branch name** for issue-number resolution.

### 2. Resolve issue number(s)

Resolve in this order:

1. **PR title** — match `<tag>: \[#(\d+)\]` (e.g. `feat: [#1573] add pr-review`).
2. **Branch name** — match `^<type>/(\d+)-` (e.g. `feat/1573-pr-review-ac-check`).
3. **PR body** — scan for `Closes #<n>` style references (`Closes`, `Fixes`, `Resolves`, comma-separated lists). Add every referenced number to the list.

If the first two yield a primary issue, also union with body references — a single PR can close multiple issues. Deduplicate the list.

**If no issue number is found anywhere, skip silently:**

- **Autonomous mode:** print exactly `APPROVED` on the first line and exit.
- **Interactive mode:** print a one-line notice — `No issue number found on PR title or branch; skipping AC review.` — and exit.

### 3. Fetch each issue

For each resolved issue number `<n>`:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/issue/fetch.sh" <n>
```

The script also prints the parent issue body when one exists. Read both.

### 4. Build the AC checklist

For each issue, build a numbered checklist:

- If the issue body has an explicit `## Acceptance criteria` section or contains `- [ ]` checklist items, **use them verbatim**. Preserve the original wording — that is what the author committed to.
- Otherwise, synthesize a numbered checklist from the issue body and the implementation outline.

**Always print the checklist before evaluation** so the verdict is auditable. If multiple issues, group items by issue and prefix each item with `[#<n>]`.

### 5. Evaluate each item against the diff

For every checklist item, determine: `met` / `partial` / `unmet`, with concrete evidence (file path + a short quote from the diff). Be specific — "implemented" is not evidence; `src/foo.ts:42` is.

Do **not** edit the working tree during evaluation — that comes next.

### 6. Output

**Interactive mode (default):** print a verbose human-readable report with these sections, then stop. Do not modify any files.

```
## AC review for PR #<n> (issue #<n>[, #<n>])

### Checklist
<numbered list with verdict + evidence>

### Verdict
<APPROVED | NEEDS FIXES>

### Required follow-ups (if any)
<numbered list — AC item reference + concrete file + instruction>
```

**Autonomous mode (`--autonomous`):** strict contract:

- First line is exactly `APPROVED` or `FIXES`.
- If `FIXES`, the second line onwards is a numbered list. Each item: AC item reference (e.g. `[#1573] item 3`) + concrete instruction + file path.

After printing the `FIXES` block, **apply the fixes** to the working tree. Do not commit — the caller decides when to commit. If a fix is unsafe to apply automatically (genuinely ambiguous design decision, requires new external dependency, etc.), leave it in the report and prefix it with `MANUAL:` so the caller surfaces it.

### 7. Notes for callers

- When invoked by an orchestrating command before a PR exists, the caller may pass the diff inline; in that mode, operate on the supplied diff rather than calling `gh pr diff`.
- This command checks AC compliance only; it does not re-run a code-quality pass.
