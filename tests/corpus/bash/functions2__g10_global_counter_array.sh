#!/bin/bash
count=0
items=()
add_item() {
  items+=("$1")
  count=$((count + 1))
}
add_item apple
add_item "red pear"
add_item cherry
echo "count=$count"
echo "n=${#items[@]}"
for it in "${items[@]}"; do echo "- $it"; done
