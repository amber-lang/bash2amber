#!/bin/bash
d=$(mktemp -d)
printf 'abcdefgh' > "$d/src"
dd if="$d/src" of="$d/dst" bs=2 count=3 2>/dev/null
cat "$d/dst"; echo
cmp -s "$d/src" "$d/dst" && echo same || echo differ
cmp -s "$d/src" <(printf 'abcdefgh') && echo proc-same
