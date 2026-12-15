#!/bin/bash
add_to() {
  eval "$1+=(\"\$2\")"
}
items=()
add_to items "one"
add_to items "two words"
for i in "${!items[@]}"; do
  echo "$i:${items[i]}"
done
