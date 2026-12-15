#!/bin/bash
d=$(mktemp -d)
exec 5>"$d/v.txt"
fd=5
printf 'via fd var\n' >&"$fd"
echo "second" 1>&$fd
exec 5>&-
cat "$d/v.txt"
