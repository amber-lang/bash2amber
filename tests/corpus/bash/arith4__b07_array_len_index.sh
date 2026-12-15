#!/bin/bash
show_last() {
  local arr=("$@")
  local last=$(( ${#arr[@]} - 1 ))
  echo "last index $last value ${arr[last]}"
  echo "mid ${arr[$(( last / 2 ))]}"
}
show_last red green blue yellow pink
