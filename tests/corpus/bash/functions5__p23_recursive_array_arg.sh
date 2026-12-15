#!/bin/bash
depth_sum() {
  local total=0 item
  for item in "$@"; do
    if [[ $item == *,* ]]; then
      IFS=, read -ra parts <<< "$item"
      total=$((total + $(depth_sum "${parts[@]}")))
    else
      total=$((total + item))
    fi
  done
  echo "$total"
}
echo "flat: $(depth_sum 1 2 3)"
echo "nested: $(depth_sum 1 4,5 2)"
