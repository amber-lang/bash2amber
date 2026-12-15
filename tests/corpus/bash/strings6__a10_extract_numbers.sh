#!/bin/bash
text="Order 12 has 3 items costing 45.50 and -7 credits, id=ab99x"
nums=()
tmp=$text
while [[ $tmp =~ (-?[0-9]+(\.[0-9]+)?) ]]; do
  nums+=("${BASH_REMATCH[1]}")
  tmp=${tmp#*"${BASH_REMATCH[1]}"}
done
printf '%s\n' "${nums[@]}"
echo "count=${#nums[@]}"
