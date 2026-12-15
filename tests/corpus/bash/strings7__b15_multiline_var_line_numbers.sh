#!/bin/bash
text=$'first\nsecond line\n\nfourth'
n=0
while IFS= read -r l; do
    n=$((n+1))
    printf '%02d|%-12s|%d\n' "$n" "$l" "${#l}"
done <<< "$text"
echo "lines=$(printf '%s\n' "$text" | wc -l)"
