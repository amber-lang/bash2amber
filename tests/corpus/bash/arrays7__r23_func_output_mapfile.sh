#!/bin/bash
list_items() {
  echo "pear"
  echo ""
  echo "apple pie"
  echo "fig"
}
mapfile -t items < <(list_items)
echo "n=${#items[@]}"
for i in "${!items[@]}"; do
  echo "$i=[${items[i]}]"
done
mapfile -t short <<< "$(list_items | grep -v '^$')"
echo "short=${#short[@]} ${short[*]}"
