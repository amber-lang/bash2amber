#!/bin/bash
list_items() {
  echo "red"
  echo "green"
  echo "blue"
}
n=0
list_items | while read -r item; do
  n=$((n + 1))
  echo "$n: $item"
done
echo "done"
