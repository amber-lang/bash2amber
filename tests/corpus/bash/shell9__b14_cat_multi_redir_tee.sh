#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'hello\n' | tee a.txt b.txt > /dev/null
printf 'more\n' | tee -a a.txt | wc -l
cat a.txt b.txt | sort | uniq -c | awk '{print $1, $2}'
cd /; rm -rf "$d"
