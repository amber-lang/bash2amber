#!/bin/bash
mixed=(1 two 3.5 "four five" -6 '' end)
echo "len=${#mixed[@]}"
echo "third=${mixed[2]} fourth=${mixed[3]}"
for i in "${!mixed[@]}"; do
  printf '%d:%s;' "$i" "${mixed[i]}"
done
echo
sum=0
for v in "${mixed[@]}"; do
  if [[ $v =~ ^-?[0-9]+$ ]]; then sum=$((sum + v)); fi
done
echo "sum=$sum"
