#!/bin/bash
get_limit() { echo 3; }
i=$(get_limit)
while (( i > 0 )); do
  echo "tick $i"
  i=$(( i - 1 ))
done
echo "done at $i"
