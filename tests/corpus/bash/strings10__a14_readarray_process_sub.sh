#!/bin/bash
readarray -t items < <(printf '%s\n' "pear" "apple" "fig")
sorted=$(printf '%s\n' "${items[@]}" | sort)
echo "$sorted"
echo "n=${#items[*]}"
echo "${items[1]^^}"
