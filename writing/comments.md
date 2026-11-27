# Code comments and doc comments

Extends the writing rules in `~/.claude/CLAUDE.md`. Those apply here too and are not repeated.

## The tells

The ways a passing moment leaks into durable text. Each is mechanical enough to catch by inspection.

| Tell | What it looks like |
|---|---|
| Conversational contamination | The comment answers a question only the discussion raised |
| Diff-referential phrasing | "now jsonb", "was revision_number", "previously", "(not text)" |
| Contrastive leftovers | "this does A, not W" — W was live in one discussion, never in the code |
| Transitional names | A name known to be changing, cemented into text that outlives the change |
| Doc drift | "now implemented", "previously stubbed", "as of" |

### On contrastive phrasing

"A, not W" is the least obvious of these and the most common.

It is usually not a style problem. It is a symptom. The pattern arises mechanically: someone says
"don't do W", and the comment comes out as "this does A, not W". A bare "not W" asserts that W's
exclusion is self-evident, and the only person to whom that is self-evident is whoever gave the
instruction. So a comment naming W with no reason attached is usually that instruction surfacing
verbatim, not a fact about the code.

Default to cutting "not W" and stating A. Keep the contrast only when both hold: a cold reader would
genuinely wonder about W, and the reason W fails traces to something checkable in the repo — a
constraint, an invariant, a test, a doc. When you keep it, put the reason in as its own sentence after
the positive statement, not folded into the same clause.

```
Good:  // Pins to the requested version.
Bad:   // Pins to the requested version, not the current object.
```

## Machine voice

Constructions that are neither wrong nor contamination. They are simply not how a person writing by hand
puts it, and they are common enough from a model to read as generated.

| Pattern | What it looks like |
|---|---|
| Cleft emphasis | "comparing at full width is what finds the change" — a plain sentence recast to sound significant |

Rewrite to the plain form: subject, verb, what happens.

## Code comments

- Keep a comment only if the fact is genuinely surprising and cannot be carried by a name or a type. A
  bounded scrollable list, a `key` on a mapped element, a cleanup in `useEffect` — these read as
  themselves. Comment the specific value or the deviation when it surprises, not the pattern.
- Prefix `NOTE:` when flagging something that needs extra consideration — a workaround, a subtle
  invariant, a non-obvious constraint. Keep it distinct from `TODO`/`FIXME`.
- Terse, in every language. A field or property doc is one sentence. Prefer one line to a paragraph.
- Don't restate a term's definition. "Idempotent, so a retried call is a no-op rather than a failure"
  becomes "Idempotent."
- Don't duplicate what an upstream source already documents. A domain type mirroring a proto should not
  copy the proto's field comments down; a `| undefined` already conveys optionality.
- Use symbolic notation sparingly. A well-placed `A -> B` can beat spelling it out, but a comment packed
  with symbols turns dense. Reach for one at the single spot where it earns its clarity.
- When asked to trim, cut to the bone in one pass rather than incrementally. Go to the minimum and let
  the reviewer add back.

### Bug narration

Keep it out of the sentence describing behavior. A comment's first job is to state the invariant. The
failure that motivated it, where it is worth recording at all, goes in its own paragraph below — never
folded into the positive statement.

```
Good:  // literal ASCII space, not \s — \s also matches non-ASCII whitespace (e.g. narrow no-break space)
Bad:   // use a literal ASCII space here because a macOS screenshot filename came through with a
       // narrow no-break space and blew up on ERR_INVALID_CHAR
```

Narration earns a paragraph when the failure is non-obvious enough that a reader would otherwise
"simplify" the code straight back into the bug. That is a judgment about the reader, not about how
memorable the incident was.

Put it inline, against the region of code responsible — not in the doc comment. A doc comment is the
contract; the bug belongs to a specific hunk, and the warning only works where someone would make the
mistake. Hoisting it to the declaration detaches it from the code it protects and pushes implementation
detail into the contract.

## Doc comments

Hold these to a stricter bar than inline comments: rarer jargon, and behavior over implementation.

- A class or interface doc says what the thing is and what it is for. Not the rationale for the design,
  not the alternatives it rules out, not what is or is not wired up yet. Naming a future consumer is
  fine; explaining the mechanism it will use is not.

  ```
  Good:  Every object the File Store has written under its object-storage prefix, recorded before the
         bytes are written. A future retention task can use it to find orphaned or old objects.
  Bad:   ...the same, plus why recording-first makes the invariant one-directional, why the path is the
         only column, and "nothing records or reads objects yet". (15 lines cut to 2.)
  ```

- A method or field doc says what it does, not why it exists. Existence rationale belongs in the commit
  message or PR description.
- Lead with what a consumer needs in order to avoid breaking something — an invariant, a precondition,
  what happens if they get it wrong — over internal representation details that don't change how it is
  called.
- A convention every sibling class already follows is usually not the invariant this doc needs to
  carry. It belongs on the shared utility, if anywhere.

## Schema and migration comments

Say what the table holds and how it is keyed. The definition directly below already lists the columns
and the key, so describing the shape restates the DDL.

```
Good:  # Every object the File Store writes under its object-storage prefix. Contains only one
       # column, which is the natural key.
Bad:   ...the same, plus paragraphs on why there is no surrogate id and where the model lives.
```
