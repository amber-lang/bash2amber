#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'k1 5\nk2 7\n' > left.txt
printf 'k1 x\nk3 y\n' > right.txt
awk 'NR==FNR { a[$1]=$2; next } ($1 in a) { print $1, a[$1], $2 }' left.txt right.txt
diff <(sort left.txt) <(sort right.txt) | grep -c '^[<>]'
cd /; rm -rf "$d"
