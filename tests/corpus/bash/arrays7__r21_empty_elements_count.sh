#!/bin/bash
arr=("" "a" "" "b" "")
nonempty=0
for e in "${arr[@]}"; do
  [ -n "$e" ] && ((nonempty++))
done
echo "total=${#arr[@]} nonempty=$nonempty"
printf '[%s]' "${arr[@]}"; echo
for e in ${arr[@]}; do printf '<%s>' "$e"; done; echo
