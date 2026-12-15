#!/bin/bash
declare -a stack
push() { stack+=("$@"); }
POPPED=
pop() {
  POPPED=${stack[-1]}
  unset 'stack[-1]'
}
push 1 2
push 3
pop; echo "pop $POPPED"
push 4 5
while (( ${#stack[@]} > 0 )); do
  pop
  echo "pop $POPPED left ${#stack[@]}"
done
