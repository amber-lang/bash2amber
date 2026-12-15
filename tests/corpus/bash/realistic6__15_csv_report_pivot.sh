#!/bin/bash
# Pivot a small sales CSV into per-region totals with sorted output
input=$(cat <<'CSV'
region,product,units,price
north,widget,4,2.50
south,gadget,1,10.00
north,gadget,2,10.00
east,widget,10,2.50
south,widget,3,2.50
CSV
)

declare -A totals units
regions=()
first=1
while IFS=, read -r region product qty price; do
  if (( first )); then first=0; continue; fi
  [[ -v totals[$region] ]] || regions+=("$region")
  revenue=$(awk -v q="$qty" -v p="$price" 'BEGIN { printf "%.2f", q * p }')
  totals[$region]=$(awk -v a="${totals[$region]:-0}" -v b="$revenue" 'BEGIN { printf "%.2f", a + b }')
  units[$region]=$(( ${units[$region]:-0} + qty ))
done <<< "$input"

IFS=$'\n' sorted=($(printf '%s\n' "${regions[@]}" | sort))
unset IFS
printf '%-8s %6s %10s\n' REGION UNITS REVENUE
for r in "${sorted[@]}"; do
  printf '%-8s %6d %10s\n' "$r" "${units[$r]}" "${totals[$r]}"
done
grand=$(printf '%s\n' "${totals[@]}" | awk '{s+=$1} END {printf "%.2f", s}')
echo "grand total: $grand"
