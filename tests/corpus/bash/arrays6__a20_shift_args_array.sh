#!/bin/bash
args=("$@")
while (( ${#args[@]} > 0 )); do
  echo "arg: ${args[0]}"
  args=("${args[@]:1}")
done
echo "done ${#args[@]}"
