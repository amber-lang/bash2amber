#!/bin/bash
double_all() {
  local -a in=("$@")
  local -a out=()
  local x
  for x in "${in[@]}"; do
    out+=($(( x * 2 )))
  done
  printf '%s\n' "${out[@]}"
}
data=(1 2 3 7)
result=($(double_all "${data[@]}"))
echo "result: ${result[*]}"
echo "len: ${#result[@]}"
