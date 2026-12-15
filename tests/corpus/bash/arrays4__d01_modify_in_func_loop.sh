#!/bin/bash
items=(alpha beta gamma)
bump() {
  local i
  for i in 0 1 2; do
    items[i]="${items[i]}!"
  done
}
for round in 1 2; do
  bump
  echo "round $round: ${items[*]}"
done
echo "count=${#items[@]}"
