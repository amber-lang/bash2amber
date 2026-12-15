#!/bin/bash
f=$(mktemp)
printf 'alpha,beta,gamma' > "$f"
mapfile -d, -t parts < "$f"
rm -f "$f"
echo "${#parts[@]}"
printf '[%s]\n' "${parts[@]}"
