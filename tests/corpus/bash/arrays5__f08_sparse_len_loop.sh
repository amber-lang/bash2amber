#!/bin/bash
a=()
a[3]=x
a[7]=y
echo "len=${#a[@]}"
for i in $(seq 0 7); do
  [[ -n ${a[i]} ]] && echo "$i=${a[i]}"
done
echo "idx: ${!a[*]}"
