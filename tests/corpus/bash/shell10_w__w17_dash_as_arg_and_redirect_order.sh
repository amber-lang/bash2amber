#!/bin/bash
d=$(mktemp -d)
echo "x" > "$d/a"
cat "$d/a" - < /dev/null | head -n 5
printf 'piped\n' | cat "$d/a" -
