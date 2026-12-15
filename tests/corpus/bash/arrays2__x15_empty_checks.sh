#!/bin/bash
empty=()
if [ ${#empty[@]} -eq 0 ]; then
  echo "empty array"
fi
if [[ -z "${empty[*]}" ]]; then
  echo "joined empty"
fi
for x in "${empty[@]}"; do
  echo "never $x"
done
empty+=(first)
echo "now ${#empty[@]}: ${empty[0]}"
