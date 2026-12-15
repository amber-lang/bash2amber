#!/bin/bash
avg_round() {
  local total=$1 count=$2
  echo $(( (total * 2 + count) / (2 * count) ))
}
avg_floor() { echo $(( $1 / $2 )); }
scores=(91 78 85 60 99 73)
t=0
for s in "${scores[@]}"; do t=$((t + s)); done
echo "floor=$(avg_floor $t ${#scores[@]}) round=$(avg_round $t ${#scores[@]})"
neg=-7
echo "neg/2=$(( neg / 2 )) neg%2=$(( neg % 2 )) rounding=$(avg_round -7 2)"
