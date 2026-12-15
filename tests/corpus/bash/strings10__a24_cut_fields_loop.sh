#!/bin/bash
data="id;name;score
1;ann;90
2;bob;75"
tail -n +2 <<< "$data" | while IFS=';' read -r id name score; do
  echo "$name:$score"
done
echo "$(cut -d';' -f2 <<< "$data" | head -n 1)"
