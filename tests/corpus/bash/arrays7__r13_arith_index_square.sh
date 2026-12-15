#!/bin/bash
a=(1 2 3 4)
for ((i = 0; i < ${#a[@]}; i++)); do
  a[i]=$((a[i] * a[i]))
done
echo "${a[*]}"
j=1
a[j+1]=$(( a[j] + a[j+2] ))
echo "${a[*]}"
for ((i = ${#a[@]} - 1; i >= 0; i -= 2)); do
  printf '%s ' "${a[i]}"
done
echo
