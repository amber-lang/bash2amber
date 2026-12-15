#!/bin/bash
# Roman numeral conversion both ways
declare -A VAL=( [I]=1 [V]=5 [X]=10 [L]=50 [C]=100 [D]=500 [M]=1000 )

to_roman() {
  local n=$1 out="" i
  local -a pairs=(1000 M 900 CM 500 D 400 CD 100 C 90 XC 50 L 40 XL 10 X 9 IX 5 V 4 IV 1 I)
  for ((i = 0; i < ${#pairs[@]}; i += 2)); do
    while (( n >= pairs[i] )); do
      out+=${pairs[i+1]}
      (( n -= pairs[i] ))
    done
  done
  printf '%s' "$out"
}

from_roman() {
  local s=${1^^} total=0 i cur nxt len=${#1}
  for (( i = 0; i < len; i++ )); do
    cur=${VAL[${s:i:1}]:-0}
    nxt=${VAL[${s:i+1:1}]:-0}
    if (( cur < nxt )); then
      total=$(( total - cur ))
    else
      total=$(( total + cur ))
    fi
  done
  echo "$total"
}

for n in 1 4 9 14 40 90 400 1994 2024 3999; do
  r=$(to_roman "$n")
  back=$(from_roman "$r")
  status=OK
  [ "$back" -eq "$n" ] || status=MISMATCH
  printf '%5d -> %-12s -> %5d %s\n' "$n" "$r" "$back" "$status"
done

for bad in mcmxc xlii Q; do
  printf '%s = %s\n' "$bad" "$(from_roman "$bad")"
done
