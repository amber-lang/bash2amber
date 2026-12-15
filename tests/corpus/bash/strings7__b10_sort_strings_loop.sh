#!/bin/bash
words=(pear Apple banana apple Cherry)
sorted=$(printf '%s\n' "${words[@]}" | sort)
echo "$sorted"
best=""
for w in "${words[@]}"; do
    if [[ -z $best || $w > $best ]]; then best=$w; fi
done
echo "max=$best"
