#!/bin/bash
moves=0
hanoi() {
  local n=$1 from=$2 to=$3 via=$4
  if (( n == 0 )); then
    return
  fi
  hanoi $((n - 1)) "$from" "$via" "$to"
  moves=$((moves + 1))
  if (( n == 3 )); then echo "move disk $n $from->$to"; fi
  hanoi $((n - 1)) "$via" "$to" "$from"
}
hanoi 3 A C B
echo "total moves: $moves"
