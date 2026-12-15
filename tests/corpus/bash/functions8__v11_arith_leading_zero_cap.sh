#!/bin/bash
read_num() { echo "009"; }
next_val() {
  local n
  n=$(read_num)
  echo $(( 10#$n + 1 ))
}
v=$(next_val)
echo "v=$v"
