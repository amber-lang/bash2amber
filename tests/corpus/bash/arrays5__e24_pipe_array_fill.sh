#!/bin/bash
words=()
printf '%s\n' b a c | while read -r w; do words+=("$w"); done
echo "after pipe: ${#words[@]}"
mapfile -t sorted < <(printf '%s\n' b a c | sort)
echo "sorted: ${sorted[*]}"
