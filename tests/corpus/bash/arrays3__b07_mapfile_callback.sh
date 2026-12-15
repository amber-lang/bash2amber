#!/bin/bash
printf 'beta\nalpha\ngamma\n' > list.txt
mapfile -t -C 'echo' -c 1 items < list.txt 2>/dev/null
mapfile -t items < list.txt
echo "count=${#items[@]}"
printf '%s;' "${items[@]}"; echo
