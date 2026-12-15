#!/bin/bash
d=$(mktemp -d); cd "$d" || exit 1
printf 'file-line\n' > f.txt
printf 'stdin-line\n' | cat f.txt - f.txt
printf 'piped\n' | cat -n - | sed 's/ *//'
cd /; rm -rf "$d"
