#!/bin/bash
f=$(mktemp)
echo 0 > "$f"
while (( $(< "$f") < 3 )); do
  n=$(( $(< "$f") + 1 ))
  echo "$n" > "$f"
  echo "wrote $n"
done
rm -f "$f"
