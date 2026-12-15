#!/bin/bash
data=(1 2 3)
work() {
  local -a data=("${data[@]}")
  data+=(99)
  echo "inner ${#data[@]} ${data[*]}"
}
work
echo "outer ${#data[@]} ${data[*]}"
