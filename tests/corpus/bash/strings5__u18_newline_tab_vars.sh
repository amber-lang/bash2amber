#!/bin/bash
nl=$'\n'
tb=$'\t'
s="a${nl}b${tb}c"
echo "$s" | od -c | head -2
echo "lines: $(printf '%s' "$s" | wc -l)"
IFS=$'\n' read -r -d '' -a parts <<< "$s"
echo "${#parts[@]}"
