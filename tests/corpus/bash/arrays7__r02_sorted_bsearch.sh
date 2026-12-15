#!/bin/bash
nums=(42 7 19 3 88 23 56 11)
sort_nums() {
  local i j tmp
  for ((i = 0; i < ${#nums[@]}; i++)); do
    for ((j = i + 1; j < ${#nums[@]}; j++)); do
      if (( nums[j] < nums[i] )); then
        tmp=${nums[i]}; nums[i]=${nums[j]}; nums[j]=$tmp
      fi
    done
  done
}
bsearch() {
  local target=$1 lo=0 hi=$(( ${#nums[@]} - 1 )) mid
  while (( lo <= hi )); do
    mid=$(( (lo + hi) / 2 ))
    if (( nums[mid] == target )); then
      echo "$mid"; return 0
    elif (( nums[mid] < target )); then
      lo=$((mid + 1))
    else
      hi=$((mid - 1))
    fi
  done
  echo "-1"; return 1
}
sort_nums
echo "${nums[*]}"
idx=$(bsearch 23); echo "idx23=$idx"
bsearch 50 || echo "missing"
