#!/bin/bash
printf '%s\n' 3 1 2 | while read -r v; do
  [ "$v" -eq 1 ] && continue
  echo "v=$v"
done
echo "pipeline done"
