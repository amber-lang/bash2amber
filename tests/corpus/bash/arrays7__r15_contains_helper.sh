#!/bin/bash
contains() {
  local needle=$1 x
  shift
  for x; do
    [[ $x == "$needle" ]] && return 0
  done
  return 1
}
allowed=(read write exec)
for op in write delete exec; do
  if contains "$op" "${allowed[@]}"; then
    echo "$op ok"
  else
    echo "$op denied"
  fi
done
contains nope "${allowed[@]}"; echo "rc=$?"
