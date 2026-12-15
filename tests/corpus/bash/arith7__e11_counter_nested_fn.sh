#!/bin/bash
count=0
bump() { count=$(( count + $1 )); }
walk() {
  local depth=$1
  if (( depth == 0 )); then bump 1; return; fi
  walk $(( depth - 1 ))
  bump 10
  walk $(( depth - 1 ))
}
walk 3
echo "count=$count"
for i in 1 2 3; do bump "$i"; done
echo "after loop count=$count"
