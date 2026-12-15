#!/bin/bash
queue=()
while (( ${#queue[@]} < 3 )); do
  queue+=("item${#queue[@]}")
done
echo "${queue[@]}"
if [[ ${#queue[@]} -eq 3 && ${queue[2]} == item2 ]]; then echo yes; fi
