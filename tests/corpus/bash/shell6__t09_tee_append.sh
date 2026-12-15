#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
echo "start" | tee log.txt > /dev/null
echo "second" | tee -a log.txt
printf 'third\n' | tee -a log.txt log2.txt | wc -l
echo "--- log.txt"; cat log.txt
echo "--- log2.txt"; cat log2.txt
rm -rf "$d"
