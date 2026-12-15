#!/bin/bash
words=(apple "kiwi fruit" banana "" cherry)
short=()
long=()
for w in "${words[@]}"; do
  [ -z "$w" ] && continue
  if [ "${#w}" -gt 5 ]; then long+=("$w"); else short+=("$w"); fi
done
printf '[%s]\n' "${short[@]}"
echo "long count: ${#long[@]}"
for i in "${!long[@]}"; do echo "$i: ${long[i]}"; done
