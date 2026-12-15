#!/bin/bash
get_count() { printf '%s' "17"; }
n=$(get_count)
echo "$(( n + 1 ))"
if (( n >= 10 )) && (( n < 20 )); then
  echo "teen-ish"
fi
let "n = n / 2" && echo "half=$n"
