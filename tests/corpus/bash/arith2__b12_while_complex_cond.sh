#!/bin/bash
arr=(4 9 13 20 25)
i=0
found=0
n=20
while (( i < ${#arr[@]} && found == 0 )); do
  if (( arr[i] == n )); then
    found=1
    echo "found at $i"
  fi
  i=$(( i + 1 ))
done
echo "found=$found i=$i"
