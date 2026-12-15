#!/bin/bash
args=(p q r s)
echo "last=${args[-1]} second-last=${args[-2]}"
while [ ${#args[@]} -gt 0 ]; do
  echo "head=${args[0]} n=${#args[@]}"
  args=("${args[@]:1}")
done
echo "done: ${#args[@]}"
