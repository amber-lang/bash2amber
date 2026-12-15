#!/bin/bash
rows=("apple:1.5:3" "kiwi:0.25:12" "melon:3:1")
printf '%-8s|%6s|%4s\n' NAME PRICE QTY
for r in "${rows[@]}"; do
  IFS=: read -r n p q <<< "$r"
  printf '%-8s|%6.2f|%4d\n' "$n" "$p" "$q"
done
