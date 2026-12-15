#!/bin/bash
d=$(mktemp -d)
printf '%s\n' "first arg" "second" "" "fourth" > "$d/args"
mapfile -t got < "$d/args"
echo "n=${#got[@]}"
for ((i=0; i<${#got[@]}; i++)); do echo "$i:[${got[i]}]"; done
