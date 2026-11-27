---
name: jj-peel
description: Split a jj commit into two by peeling one part off in the working copy, for when hunk-wise `jj split` cannot separate the parts cleanly. Use when asked to peel, or to split a commit whose two halves share hunks or need glue edits to stand alone.
argument-hint: "<commit> <what goes in the second commit>"
---

# jj peel

Splits a combined commit C into A, then B on top of it.

`jj split` works when A and B are disjoint sets of files/hunks. Peeling works when they are not: when the
two changes interleave within a hunk, or when A only stands alone after edits that C never contained.

The idea: sit an empty working copy on C and edit it until the on-disk tree is exactly A. The
working-copy diff is then "C minus B". Its revert is B. Squashing the working copy into C turns C
into A.

## Steps

1. Place the working copy on top of C, or verify it is already there.
   If the user is not comfortable with agents manipulating history, prompt teh user to do so.
2. Remove everything belonging to commit B, and add anything A needs to stand on its own.
   Some churn between A and B is expected, which will get removed with B.
   At the end, the on-disk state should be exactly the desired final state of A.
3. Verify the current on-disk state.
4. Revert the working copy changes -- the reversion becomes B.
5. Squash the working copy changes into C -- the combined commit is A.
6. Final verification and report. Include statistics, such as line count belonging to each commit.
