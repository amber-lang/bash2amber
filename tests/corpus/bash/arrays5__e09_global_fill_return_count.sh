#!/bin/bash
found=()
collect() {
  found=()
  local f
  for f in *.txt; do
    [[ -e $f ]] && found+=("$f")
  done
  return ${#found[@]}
}
collect
echo "status=$?"
echo "found=${#found[@]}"
echo "tmp files made"
printf 'x' > b.txt; printf 'y' > a.txt
collect
rc=$?
echo "rc=$rc"
echo "found: ${found[*]}"
