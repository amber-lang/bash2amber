#!/bin/bash
f=$(mktemp)
printf 'alpha 3\nbeta 11\ngamma 7\n' > "$f"
names=(); sizes=()
while read -r name size; do
  names+=("$name")
  sizes+=("$size")
done < "$f"
rm -f "$f"
for i in "${!names[@]}"; do
  if (( sizes[i] > 5 )); then echo "${names[i]} big"; else echo "${names[i]} small"; fi
done
