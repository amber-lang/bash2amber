#!/bin/bash
printf '%s\n' 'error: disk full' 'info: ok' 'error: timeout' 'warn: slow' > log.txt
grep 'error' log.txt | sed 's/^error: //' | sort -r
grep -v info log.txt | wc -l
