#!/bin/bash
d=$(mktemp -d)
printf 'a\tb\nccc\td\n' > "$d/t"
nl -ba "$d/t" | sed 's/^ *//'
cat -n "$d/t" | head -1 | tr -s ' '
printf 'x\ty\n' | expand -t 4 | od -An -c | tr -s ' '
