#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  local n=${#stack[@]}
  if (( n == 0 )); then
    echo "empty"
    return 1
  fi
  unset 'stack[n-1]'
  stack=("${stack[@]}")
}
push a
push b
push c
echo "size ${#stack[@]} top ${stack[-1]}"
pop
echo "size ${#stack[@]} top ${stack[-1]}"
pop; pop
pop || echo "pop failed"
