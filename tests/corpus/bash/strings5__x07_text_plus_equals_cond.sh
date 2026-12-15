#!/bin/bash
list=""
for n in 1 2 3; do
  if [[ -z $list ]]; then list="$n"; else list+=", $n"; fi
done
echo "$list"
if [[ $list == *"2"* ]]; then echo "has 2"; fi
echo "${list//[^0-9]/}"
