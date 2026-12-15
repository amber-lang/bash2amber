#!/bin/bash
f=$(mktemp -d)/data.txt
printf '%s\n' "first line" "second one" "third" > "$f"
lines=()
while IFS= read -r line; do
  lines+=("$line")
done < "$f"
echo "n=${#lines[@]}"
for l in "${lines[@]}"; do echo "[$l]"; done
rm -f "$f"
