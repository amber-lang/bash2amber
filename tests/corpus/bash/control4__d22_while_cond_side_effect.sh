#!/bin/bash
q=(a b c)
while [[ ${#q[@]} -gt 0 ]]; do
  item=${q[0]}
  q=("${q[@]:1}")
  echo "item=$item left=${#q[@]}"
  [[ $item == b ]] && q+=(d)
done
echo "final=${#q[@]}"
