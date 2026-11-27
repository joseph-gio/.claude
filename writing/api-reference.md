# Published API reference

Extends the writing rules in `~/.claude/CLAUDE.md`. Those apply here too and are not repeated.

Applies to classes and types meant to be consumed by others — reference generated from proto or Conjure
schemas, an OpenAPI description, a crate published to crates.io, a client library shipped to users. The
defining property is intent: the reader consumes the API without access to the repo, which makes this
the strictest surface.

Language visibility is not the test. A `pub` type in a workspace-local crate, consumed only by sibling
crates in the same repo, is internal — its doc comment follows `~/.claude/writing/comments.md`. Publish
that same crate and it becomes API reference, with no change to the code.

- State the caller-facing contract only: what the field or message *is* to a consumer.
- Describe current behavior only. No planned-but-unshipped features — a speculative clause is noise or
  a false promise to someone who cannot see the roadmap.
- No implementation details. How the value is produced or maintained, and which service owns it, leak
  internals the caller does not need.
- No internal design rationale and no negative asides ("no separate 'updated by' is tracked"). Those
  answer questions that arose in design discussion.
- No repo-relative paths. A citation must be reachable by whoever reads the comment, not just by
  whoever edits the repo. Verifying a claim against an internal doc while writing is fine; naming that
  doc's path in published reference sends the reader somewhere they structurally cannot follow.
- No names known to be temporary. A dev-only prefix reflects current status, not the final API surface.
- **Cut the comment entirely when the field name already says it.** For `updated_at`, `created`, or
  `rule_rid`, a comment restating the name is noise. Deleting beats trimming.
