#!/bin/bash
sum_upto() {
  local i total=0
  for (( i = 1; i <= $1; i++ )); do
    total=$(( total + i ))
  done
  echo "$total"
}
echo "sum=$(sum_upto 10)"
r=$(sum_upto 4)
echo "r=$r"
