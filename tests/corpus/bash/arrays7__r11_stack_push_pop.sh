#!/bin/bash
stack=()
push() { stack+=("$1"); }
pop() {
  if (( ${#stack[@]} == 0 )); then
    echo "empty" >&2
    return 1
  fi
  top=${stack[-1]}
  unset 'stack[-1]'
}
push 1; push 2; push 3
pop && echo "popped $top"
pop && echo "popped $top"
echo "left: ${stack[*]} n=${#stack[@]}"
pop; pop || echo "pop failed rc=$?"
