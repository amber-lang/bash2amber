#!/bin/bash
printf 'a b\tc\n d\te f\n' > tabs.txt
while IFS=$'\t' read -r c1 c2 c3; do
  echo "[$c1|$c2|$c3]"
done < tabs.txt
