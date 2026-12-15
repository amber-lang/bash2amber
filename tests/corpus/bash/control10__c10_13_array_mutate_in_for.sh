#!/bin/bash
queue=(one two three)
for item in "${queue[@]}"; do
  echo "proc $item"
  if [[ $item == two ]]; then
    queue+=(four)
  fi
done
echo "count=${#queue[@]}"
i=0
while (( i < ${#queue[@]} )); do
  [[ ${queue[i]} == three ]] && { queue=("${queue[@]:0:i}" "${queue[@]:i+1}"); continue; }
  ((i++))
done
echo "${queue[*]}"
