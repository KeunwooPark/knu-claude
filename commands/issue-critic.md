---
description: Critique a GitHub issue, then drive an interactive Q&A loop to refine it. Does not branch or implement.
argument-hint: [issue-number]
---

Read GitHub issue #$ARGUMENTS from the current repository and produce a structured critique that helps the author improve the issue itself, then drive an interactive Q&A loop to refine the rewrite until the author is done.

This command is **read-only by default**. Do not create a branch, modify code, or write files. The goal is to develop the issue, not to start implementing it. The one sanctioned mutation is the optional write-back at convergence (step 5) — and only when the author explicitly confirms it.

Steps:

1. Run:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/issue/fetch.sh" $ARGUMENTS
   ```

   The output contains the issue body and, if one exists, the parent issue body. Read both. When a parent issue is present, weigh the issue's clarity and scope against the parent's stated goals.

2. Read any source files, the project's own rules (its `.claude/rules/` or `CLAUDE.md`), or related issues needed to ground the critique. Do not guess at conventions — verify them in the repo.

3. Produce a critique with these sections, in this order. All sections — including the Suggested rewrite block — are written in English per the language rule in `${CLAUDE_PLUGIN_ROOT}/rules/create-issue.md`. Quoted UI strings stay in their original language inside the surrounding English sentence.
   - **Summary** — one or two sentences restating what the issue currently asks for, in your own words. Flag immediately if you had to guess.
   - **Clarity** — is the title precise; is the desired outcome stated; is the motivation explained? Quote ambiguous phrasing and explain why it's ambiguous.
   - **Scope** — too broad / too narrow / mixes concerns? Does it fit a single branch type per `${CLAUDE_PLUGIN_ROOT}/rules/git-branching.md` (`feat`, `fix`, `chore`, `docs`, `test`, `refactor`)?
   - **Acceptance criteria** — list what's present and what's missing. If absent, propose a testable checklist.
   - **Edge cases & open questions** — surface what the author likely hasn't considered (failure modes, empty/large inputs, auth states, web vs native, ko/en localization, fingerprint-affecting changes, migrations, etc.). Be specific to the issue, not generic.
   - **Technical risks & dependencies** — interactions with existing code, packages, API routes, schema, release flow, or other in-flight issues. Cite file paths or rules where relevant.
   - **Suggested rewrite** — a clean Markdown block the author can paste back into the issue. Include a concrete title following `${CLAUDE_PLUGIN_ROOT}/rules/create-issue.md`, a clear problem statement, a top-level `## Acceptance criteria` section, and an outline of the implementation approach when useful. Keep it tight — improve, don't pad.
     - The `## Acceptance criteria` section is **mandatory** and must contain at least one testable checkbox item. Never emit a rewrite with the AC section silently dropped.
     - If the source issue is too thin to infer concrete AC (vague goal, missing context, no clear outcome), **skip the rewrite block entirely** and emit this single line in its place: `> issue too thin to rewrite — answer the open questions first`. Still emit every other section (Summary, Clarity, Scope, Acceptance criteria audit, Edge cases & open questions, Technical risks & dependencies, Open questions for the author).

4. End the initial critique with a short list of **Open questions for the author** — anything you couldn't resolve from the repo and need them to decide. Then **drive an interactive Q&A loop** instead of ending the turn. **You are the one asking the questions**; the goal is to interrogate the author until every ambiguity in the rewrite is resolved:
   1. Each round: first print the full critique + **Suggested rewrite block** as prose, then pose your open questions via `AskUserQuestion` as the **last action** of the turn. Never place questions before or interleaved with the rewrite.
   2. When posing questions through `AskUserQuestion`:
      - Provide 2–4 concrete options per question.
      - For open-ended questions where the best answer is unclear, supply best-guess options and rely on the built-in **"Other"** free-text entry rather than asking a plain-text question. Use a plain-text question only when the question is genuinely too exploratory to express as discrete options.
      - Set `multiSelect: true` when the answers are not mutually exclusive.
      - If you have more than 4 questions in a round, split them across sequential `AskUserQuestion` calls — do not trim or drop questions.
      - Never duplicate a question within a turn.
      - If the rewrite has no remaining ambiguity, skip the picker entirely and proceed to step 5.
   3. When the author answers, fold their answers into a **fresh, full Suggested rewrite block** — re-emit the complete rewrite (not a diff), keeping the mandatory `## Acceptance criteria` section with at least one testable checkbox. If the issue was previously too thin to rewrite, the answers may now make it rewritable; emit the rewrite once enough is known, otherwise keep the `> issue too thin to rewrite — answer the open questions first` line.
   4. Re-read your own revised rewrite and find what is **still** ambiguous, underspecified, or unverified. If anything remains, pose the next round of questions (following the rules in step 4.2) and loop back to step 4.1.
   5. If the author asks _you_ a question or changes direction mid-loop, answer it or adjust the rewrite accordingly, then resume driving your own questions.
   6. **Stop when you have no more questions** — when the rewrite is unambiguous and implementable. The author may also end the loop early (e.g. "done", "looks good"); honor that, but until they do, keep driving until your own questions are exhausted.

5. **At convergence**, print the final rewrite and **offer** to write it back to the issue via `AskUserQuestion` (two options: apply the edit / decline and leave it to the author): update the title and body via `gh issue edit`. If `.claude/knu.json` defines `issueLabels.refined` (a non-empty label), also apply that label via `gh issue edit <n> --add-label <label>`; skip the label step otherwise. Only perform the write if the author **explicitly confirms** in their reply. If they decline or don't respond to the offer, stay read-only and leave the write to them.

**IMPORTANT: This command is read-only apart from the explicitly confirmed write-back in step 5. Do NOT create a branch, do NOT modify any files, and do NOT call `gh issue edit` until the author has explicitly confirmed the write-back offer. The Q&A loop itself is conversational — it mutates nothing.**
