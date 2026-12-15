#!/bin/bash
d=$(mktemp -d)
printf 'b 2\na 1\nb 3\n' | sort -k1,1 -s > "$d/x"
printf 'a red\nb blue\n' > "$d/y"
join "$d/x" "$d/y" | awk '{print $1, $2, $3}'
sort -u <<< "$(printf 'z\ny\nz\n')"
