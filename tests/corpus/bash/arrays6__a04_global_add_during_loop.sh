#!/bin/bash
queue=(one two)
add_item() {
  queue+=("$1")
}
count=0
for item in "${queue[@]}"; do
  count=$((count + 1))
  echo "visit $item"
  if [ "$item" = one ]; then
    add_item three
  fi
done
echo "count=$count total=${#queue[@]}"
echo "last=${queue[-1]}"
