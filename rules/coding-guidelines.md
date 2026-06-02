---
description: Core coding guidelines for all development work
globs:
---

# Coding Guidelines

## Principles

- Readability first.
- Don't optimize for performance unless asked.
- Don't introduce abstractions, options, or features the current task doesn't require.

## Functions & files

- Extract a function when a block operates at a different level of abstraction than its surroundings, mixes unrelated concerns, or would otherwise need a what-comment. Don't extract just because a function is long.
- Keep callbacks passed to `.map`/`.filter`/`.reduce`/`.forEach`/etc. thin, and pass named functions by reference (`items.map(toPatchedItem)`). The same triggers as above apply inside an inline arrow: if it branches, mutates outer state, or needs a what-comment, extract it into a named function. A single-expression callback stays inline at one level (`xs.map((x) => x.id)`, `xs.filter(isActive)`). **Never nest one of these callbacks inside another** — `xs.map((x) => x.items.map(...))` is two named functions waiting to be extracted, regardless of whether the inner callback is trivial.
- Do not nest ternary operators. If a value depends on more than one condition, extract a named function, use `if/else`, or a lookup map — whichever is most readable. "Nested" means a ternary whose `then` or `else` branch is itself a ternary, regardless of formatting. Single-condition ternaries are fine.
- Prefer top-down organization: exported functions and classes first, non-exported helpers below. Use `function` declarations so hoisting works, or place helpers above their first caller. A helper tightly coupled to one exported function may live adjacent to it.

## Reuse & duplication

- Before creating a new component or utility, search the codebase for an existing one and reuse what fits. If you add a new one, the PR description must state what you considered and why it didn't fit.

- Prefer duplication over the wrong abstraction. The decision turns on **intent and what differs**, not surface similarity:
  - **Extract a parameterized function** when two or more blocks encode the _same intent_ and differ only in **values** (literals, identifiers, config) while the logic and control flow are identical. Lift the differing values into parameters and call the shared function — this is duplicated _logic_, and it should be removed even when the code is not character-for-character identical.
  - **Leave duplicated** when blocks merely _look_ similar but encode different intent, have diverging control flow, or would evolve independently.
  - Smell test: if you need a boolean/`mode` flag that changes which branch of the extracted body runs, the blocks don't share intent — keep them separate.

- **No re-export shims when moving files.** When relocating a module, rewrite every importer to the new canonical path in the same PR and delete the original file. Do not leave a one-line `export *` shim at the old path.

## Comments

- Explain _why_, not _what_. If a comment is needed to describe what a block does, extract a named function instead.

## Tests

- Add unit tests when adding or changing logic. Pure visual or type-only changes don't need them.
- Cover both success and failure paths — never only the happy path.
- For logic-heavy work, prefer TDD: write the failing test first, then make it pass.

## Documentation

- When behavior or conventions change, update the matching project docs (`CLAUDE.md` or rule files) in the same PR.
