#!/bin/bash
rows="x 1
y 22
z 333"
count=0
while read -r name num; do
  if [[ ${#num} -gt 1 && $name != "y" ]]; then
    echo "long $name $num"
  elif [ "$num" = "1" ]; then
    echo "one $name"
  fi
  count=$((count + 1))
done <<< "$rows"
echo "count=$count"
