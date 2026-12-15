#!/bin/bash
data=(5 3 9 1 7 2)
insert_sort() {
  local i j key
  for ((i = 1; i < ${#data[@]}; i++)); do
    key=${data[i]}
    j=$((i - 1))
    while (( j >= 0 && data[j] > key )); do
      data[j+1]=${data[j]}
      ((j--))
    done
    data[j+1]=$key
  done
}
insert_sort
echo "sorted: ${data[*]}"
