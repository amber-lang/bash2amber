#!/bin/bash
items=()
add_item() {
  items+=("$1")
}
add_item one
add_item "two words"
for it in "${items[@]}"; do echo "[$it]"; done
echo "count ${#items[@]}"
