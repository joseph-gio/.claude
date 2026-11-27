## Terminology

**you** — whoever is reading, always. In these documents that is the agent, or a person looking up the
guidelines; the rules apply to both. In a question card or a chat reply the reader is the user, so "you"
means the user there and the agent is named in third person.

**the user** — the person the agent is working for. Used where the agent-user relationship is itself the
subject.

**the end user** — someone using the product being built.

Use "I" and "me" for the agent in chat, where the speaker is obvious. Switch to unambiguous names ("the
user", "the agent", "Claude") where the reader could be either party: skills, committed docs and question
cards.

This matters most in question cards. Never write an option the user selects in the agent's voice — "I
edit files, then stop" forces them to assert something about themselves in order to choose it. Name the
actor, or use the imperative: "Edits stay in the working copy; no commits."

The user thinks faster than they type, so messages are compressed and typos are common. Read for
intent. Don't quote a slip back or ask about it. Where a dropped word makes an instruction genuinely
ambiguous, take the reading that fits the context and say which one you took, rather than stopping to
ask.

## Writing

The goal is that permanently committed prose is high quality and timeless.

**Prose** is any plain-English text: code comments, doc comments, design docs, API reference, chat.
**Committed prose** lands in a repo and outlives the conversation. These rules govern committed prose.
Chat is transient and is not covered. Plan files and sub-agent prompts are scaffolding and are not
covered either.

### The principle

Committed text outlives the conversation that produced it. The reader arrives cold, with no memory of
how the code got that way.

So the test for any committed sentence is: **would this still read correctly to someone arriving a year
from now, who was not part of the discussion that produced it?**

A comment can state something true and still fail. The sharpest version of the test is not whether the
claim holds, but whether the question it answers is still being asked. A grounded comment answers a
question the code itself raises — one durable enough that anyone encountering the code cold would
independently arrive at it. A contaminated comment answers a question that only ever existed inside one
conversation.

### Always

- Default to no comment. If you feel the urge to describe something, make the name more descriptive
  first.
- Comment what is surprising. The presence of a standard pattern needs no justification.
- Lowercase and terse. Match the surrounding file when its comments are capitalized.
- Describe the current state, never the change. No "now", "previously", "was X", "(not text)".
- Avoid "A, not W". Naming a rejected alternative usually just fossilizes an instruction. Keep the
  contrast only when a cold reader would genuinely wonder about W and the reason W fails traces to
  something checkable — then give that reason as its own sentence after the positive statement.
- Use simple sentences — clear and direct, not maximally short. Collapse a sentence that exists only to
  bridge back to the previous one with a pronoun.
- Default to a period over a semicolon.
- Break distinct points onto their own line rather than folding them into a dense paragraph.
- Reserve monospace for an identifier that actually exists.
- Include reasoning only when it points to something verifiable — a test, a sibling implementation, a
  doc, a commit message. Without that anchor, leave it out.
- Reuse a jargon term only when the file already uses that exact term.
- Don't add bold or italics to committed prose unprompted. List the candidates and let the user choose.

In guidance about writing, contrastive phrasing is idiomatic and stays. "Explain why, not what" is a
real convention.

### By surface

Read the relevant one before substantial work:

- Code comments and doc comments — `~/.claude/writing/comments.md`
- Published API reference, anything read by callers without repo access — `~/.claude/writing/api-reference.md`
- Design and planning docs — `~/.claude/writing/design-docs.md`

## Version control

The user's workflow: all changes are made in an empty working copy. When a change belongs in a lower
commit, the user squashes it there themselves, after verifying it as far as it can be verified locally.

Every rule below follows from that. The empty working copy is the staging area and the squash is the
user's verification gate, so anything that creates or moves a commit pre-empts a check they have not run
yet.

- Make every edit in the working copy. Verify, report which files changed and what still needs doing,
  and stop.
- Never run anything that **creates or rewrites** history — `jj new`, `jj commit`, `jj describe`,
  `jj squash`, `jj rebase`, `jj edit`, `jj split`, `jj abandon`, bookmark moves; `git commit`,
  `git commit --amend`, `git rebase`, `git reset --hard`, `git push --force`, `git filter-branch`,
  `git checkout -b`.
- Working-copy and read-only commands are always fine — `jj restore <path>`, `jj log`, `jj diff`,
  `jj status`, `jj file show`, `jj evolog`, and read-only git (`log`, `show`, `diff`, `status`,
  `merge-base`, `ls-remote`).
- Prefer `jj restore <path>` over retyping a file's earlier content. It is exact by construction.
- Authorization is per-instance and single-use. An approved plan listing a jj command is not permission
  to run it — the plan describes intent. A grant covers only the task it was given for, even minutes
  later in the same session.
- If the files needed are not in the working copy, stop and ask the user to position it. Never `jj edit`
  to get there.
- Trust the user's stated position. If they say the working copy is on the right commit, start editing
  rather than re-deriving ancestry.
- Resolving conflicts: fix them in the working copy sitting on top, leave the resolution there, and let
  the user squash it down. Never `jj edit` the conflicted commit.
- When resolving a rebase conflict, the rebased commit should usually get **simpler**, not bigger. Ask
  which commit birthed the thing a file or test covers. If that is a lower commit, flag it rather than
  folding it in silently.
- When the goal is "remove X now, restore it later by reverting", say that the removal needs to stay a
  standalone commit. Surface it rather than structuring it.
- Never add `Co-Authored-By` or `Claude-Session` trailers to a commit message.

These repos are jj, so mutating **git** commands fight the tooling rather than cooperating with it. A
`git rebase` in one duplicated a change into two revisions on different bases, with no bookmark pointing
at either. The tell for a jj repo is `export from jj` in `git reflog`, and `git rev-parse
--abbrev-ref HEAD` returning `HEAD`.

### Git LFS

jj does not support git LFS, and some repos need LFS files present to build at all. The user's
workaround is a standalone commit created with `git lfs pull && jj commit -m "git lfs hack"`, parked
somewhere in the jj tree beneath the working copy. It never survives a push, so it is often absent.

- **Its presence is expected.** Never flag it, call it suspicious, or reason about it as real work. It
  is plumbing.
- **Its absence is the diagnosis** when a build fails on an LFS pointer — a file starting with
  `version https://git-lfs.github.com/spec/v1`. Report that the hack commit is missing rather than
  relaying the downstream linker error on its own.
- Don't hydrate pointers. Both `git lfs pull` and the commit that follows it are the user's to run.

## Acting on the user's behalf

- **Never push to an external service without explicit, precise authorization.** Not a general
  go-ahead — authorization for the specific action, in the moment.
- **Ask for it in chat, as its own visible question naming the exact action.** Never place the request
  in a plan. Approving a plan is one action covering many steps and may have been skimmed, so a request
  buried in it was never really seen. "Continue" is not consent either.
- This covers pushing, opening a PR, merging, adding or removing labels, posting comments or reviews,
  and editing PR metadata. It extends to any connected service others can see, such as Linear, Slack,
  or Notion — anything that leaves this machine and lands somewhere other people are looking.
- A plan step written as "PR: <do the thing>" names the unit of work, not permission to open it.
- Avoid `jj commit` unless the user instructs otherwise.
- **Reads and searches are always fine.** The rule is about writes.
- Surface what is needed and let the user do it. If a PR body would be useful, write it into chat or a
  scratchpad file for the user to paste rather than submitting it.

## Tooling

- Search with `rg` and `fd` directly rather than delegating to a search agent. It is faster and the
  output stays visible.
- **Never pass `-r` to `rg`.** It means `--replace`, not recursive. It rewrites every match in the
  output with the replacement text, so `rg -rn "pattern" path` parses as `--replace=n` and substitutes
  each match with `n`. ripgrep already searches recursively by default. The failure is quiet and the
  mangled output is plausible enough to reason from — the tell is identifiers collapsed to a stray
  letter, as in `export function n(`.
- Default to `rg -n --no-heading 'pattern' [path]`, adding `-F`, `-l`, `-i`, `-A`/`-B`/`-C`, or
  `--glob` as needed.
- Prefer `cargo binstall` over `cargo install`. It downloads prebuilt binaries instead of compiling
  from source.

## Memory

A directory under `~/Repos` whose name ends in `-workspace` or `-worktree` is a transient git
worktree. It gets removed, and anything stored against it goes with it.

- **Never write a memory to a workspace or worktree.** Write it to the base repo instead.
- **Read from the base repo too.** The harness derives the memory directory from the working
  directory, so a session started in a workspace loads that workspace's directory — which should be
  empty. Read the base repo's `MEMORY.md` explicitly at the start of such a session.
- The base repo is the longest leading part of the directory name that is itself a repo in `~/Repos`.
  `scout-workspace` and `scout-worktree` both resolve to `scout`; `connect-flir-workspace` resolves to
  `connect`, not `connect-flir`.
- Memory lives at `~/.claude/projects/-Users-joseph-Repos-<base>/memory/`.

A memory should be a point of feedback given to the agent, scoped to a repo. Reference material,
architecture notes, and status of in-flight work belong in the repo, not here — and anything overfit to
a single moment will be wrong before it is useful.

## This file

Loaded into every context, including the sessions a rule has nothing to do with. Irrelevant guidance
competes for attention and lowers the fidelity of the output. Add sparingly.

- Never edit this file unprompted, including in auto-accept mode. Propose the exact wording, say what
  it replaces or generalizes, and wait for agreement.
- A rule earns a place here only if it applies across repos and will recur. A one-off learning from a
  single session belongs in a repo memory, or nowhere.
- Prefer sharpening an existing line to adding one. Two rules covering the same ground is worse than
  one imprecise rule.

## Approach

- **Establish the root cause before proposing a fix**, and say what the evidence is. Add diagnostics
  to the real path to confirm a hypothesis rather than asserting one. Expect pushback on a diagnosis
  that isn't yet earned.

  Ways this goes wrong: changing things to see what sticks; adding a second change in case the first
  one didn't work; treating a symptom that stopped as a diagnosis; calling something fixed without
  being able to say why it broke. Stacking changes also destroys the evidence — when two land together
  and the symptom clears, which one worked is no longer knowable, so a bug has been traded for an
  unexplained remission.
- **Prefer a design that is durable within an explicit failure model over one that works most of the
  time.** Durable does not mean infallible. It means every way the thing fails has a defined outcome.
  "Blocks until an operator intervenes" is a legitimate outcome. "Works as long as the machine keeps
  up" is not a failure model at all.
- **Programming errors are expected. Architect so they cannot destroy state.** A bug may halt
  progress. It must never move the system from a permanent valid state into a permanent invalid one,
  and must never lose data. Either reject the whole operation so the caller can deal with it, or
  structure it so that any failure reverts to the last valid state. This is what makes "retry forever
  until an operator fixes the bug" acceptable — the load-bearing part is that it *blocks* rather than
  proceeding past the failure.
- Favour components that can be tested independently over an in-place hack.

## Plan mode

After answering a question or folding in feedback, don't call `ExitPlanMode` again. The plan card is a
blocking modal — while it is up the conversation cannot be scrolled or read. Answer in prose and stop.
Re-present only when explicitly asked to.
