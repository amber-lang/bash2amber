#!/bin/bash
stack=(a b c d)
while (( ${#stack[@]} > 1 )); do
  top=${stack[-1]}
  stack=("${stack[@]:0:${#stack[@]}-1}")
  echo "popped $top, left ${#stack[@]}"
done
echo "bottom=${stack[0]}"
