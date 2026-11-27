# Design and planning docs

Extends the writing rules in `~/.claude/CLAUDE.md`. Those apply here too and are not repeated.

- Use plain, semantic, human-readable terms. Avoid type names, code identifiers, and jargon unless the
  term was introduced earlier in the same document.
- Describe a schema's intended shape in English prose. No inline code, no column-name lists.
- Short, simple sentences.
- Keep it timeless. Never reference the doc's prior state or the fact that anything changed. Write a
  new item in plain present tense as if it had always been there. Before finishing, scan for
  conditional and temporal words: would, now, previously, as of, stubbed, harder.
- When extending a doc that compares several peers, match the baseline peer's level of detail — no more
  and no less. Adding detail one peer lacks breaks the map's symmetry, even when that detail exists in
  the implementation.
- No inline emphasis in body prose; headings are fine. Don't apply emphasis yourself. After an edit,
  list the phrases you would have emphasized and let the author add it selectively.
