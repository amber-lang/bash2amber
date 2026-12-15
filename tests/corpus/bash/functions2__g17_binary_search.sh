#!/bin/bash
bsearch() {
  local -a arr=(1 3 5 7 9 11 13)
  local target=$1 lo=0 hi=$(( ${#arr[@]} - 1 )) mid
  while (( lo <= hi )); do
    mid=$(( (lo + hi) / 2 ))
    if (( arr[mid] == target )); then
      echo "$mid"
      return 0
    elif (( arr[mid] < target )); then
      lo=$(( mid + 1 ))
    else
      hi=$(( mid - 1 ))
    fi
  done
  echo "-1"
  return 1
}
for t in 7 4 13; do
  idx=$(bsearch "$t")
  echo "search $t -> $idx"
done
