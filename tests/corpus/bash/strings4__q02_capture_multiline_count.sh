#!/bin/bash
gen() {
  local i
  for i in 1 2 3; do
    printf 'line %s\n' "$i"
  done
}
text=$(gen)
n=0
while IFS= read -r l; do
  n=$((n+1))
  echo "$n: $l"
done <<< "$text"
echo "total=$n"
