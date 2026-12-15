#!/bin/bash
text=$'alpha\nbeta\n\ngamma'
mapfile -t lines <<< "$text"
echo "count=${#lines[@]}"
for l in "${lines[@]}"; do echo "<$l>"; done
d=$(mktemp -d); cd "$d" || exit 1
printf '3\n1\n2\n' > nums
mapfile -t sorted < <(sort -n nums)
echo "${sorted[*]}"
cd /; rm -rf "$d"
