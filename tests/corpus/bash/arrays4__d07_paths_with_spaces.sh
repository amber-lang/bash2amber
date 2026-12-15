#!/bin/bash
paths=("/tmp/my dir/file one.txt" "/tmp/other/two words" "plain")
for p in "${paths[@]}"; do
  base=${p##*/}
  echo "base=[$base] len=${#p}"
done
printf '%s\n' "${paths[0]}"
echo "${paths[1]}" | tr ' ' '_'
