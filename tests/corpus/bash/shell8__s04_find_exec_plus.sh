#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
mkdir sub
printf 'a\nb\n' > sub/one.txt
printf 'c\n' > two.txt
find . -type f -name '*.txt' -exec wc -l {} + | sort -k2
find . -type f -exec cat {} + | sort | tr '\n' ' '; echo
cd /; rm -rf "$d"
