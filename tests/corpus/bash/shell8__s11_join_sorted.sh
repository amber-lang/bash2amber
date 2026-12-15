#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf '1 alice\n2 bob\n3 carol\n' > names.txt
printf '2 90\n3 75\n4 60\n' > scores.txt
join names.txt scores.txt
echo "--- unpaired"
join -a1 names.txt scores.txt
join -v2 names.txt scores.txt
cd /; rm -rf "$d"
