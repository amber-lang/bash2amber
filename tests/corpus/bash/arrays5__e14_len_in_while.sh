#!/bin/bash
stack=(one two)
while [ ${#stack[@]} -gt 0 ]; do
  top=${stack[-1]}
  unset 'stack[-1]'
  echo "popped $top, left ${#stack[@]}"
  if [ "$top" = two ]; then stack+=(uno); fi
done
