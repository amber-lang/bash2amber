#!/bin/bash
d=$(mktemp -d)
printf '1 one\n2 two\n' > "$d/lookup"
printf '2\n3\n1\n' | awk -v f="$d/lookup" '
  BEGIN { while ((getline line < f) > 0) { split(line, a, " "); name[a[1]] = a[2] } }
  { print $1, (($1 in name) ? name[$1] : "?") }'
