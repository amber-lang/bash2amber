#!/bin/bash
filter() {
  local pat=$1
  grep -- "$pat" | sed 's/^/> /'
}
text=$'alpha\nbeta\ngamma'
out=$(printf '%s\n' "$text" | filter a)
echo "$out"
pat="^b"
printf '%s\n' "$text" | filter "$pat"
