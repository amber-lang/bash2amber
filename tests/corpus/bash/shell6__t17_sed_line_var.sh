#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'l1\nl2\nl3\nl4\n' > f.txt
n=2
sed -n "${n}p" f.txt
sed -n "$((n + 1)),\$p" f.txt
sed "${n}d" f.txt | tr '\n' ' '; echo
sed -i.bak "s/l3/L3/" f.txt
cat f.txt | tr '\n' ' '; echo
ls f.txt.bak >/dev/null && echo "backup made"
cd /; rm -rf "$d"
