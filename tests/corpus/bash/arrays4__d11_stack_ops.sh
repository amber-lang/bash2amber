#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  local top=${stack[-1]}
  unset 'stack[-1]'
  echo "$top"
}
push one; push two; push three
pop
pop
echo "depth=${#stack[@]}"
push four
echo "now: ${stack[*]}"
