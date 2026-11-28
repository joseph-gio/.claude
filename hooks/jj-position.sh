#!/bin/sh
# UserPromptSubmit: report the jj working-copy position. Silent outside a jj repo.
command -v jj >/dev/null 2>&1 || exit 0
jj workspace root >/dev/null 2>&1 || exit 0

echo "<jj-position>"
jj log --color never --no-pager --no-graph -r 'ancestors(@, 5)' \
  -T 'separate(" ", change_id.shortest(8), commit_id.shortest(8), if(empty, "(empty)"), if(conflict, "(conflict)"), if(description, description.first_line(), "(no description)")) ++ "\n"' \
  2>/dev/null
echo "</jj-position>"
