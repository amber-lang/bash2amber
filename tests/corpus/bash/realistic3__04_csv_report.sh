#!/bin/bash
# CSV report: totals per category, with quoted fields
data='region,category,amount,note
north,books,12.50,"hardcover, large"
south,toys,7.25,
north,toys,3.00,gift
east,books,20,"ok"
south,books,0.75,used
east,toys,11.10,"multi
word"
'
declare -A total count
header=1
ncols=0
while IFS=, read -r region cat amount note; do
    if (( header )); then
        header=0
        ncols=4
        continue
    fi
    [[ $region ]] || continue
    total[$cat]=$(awk -v a="${total[$cat]:-0}" -v b="$amount" 'BEGIN { printf "%.2f", a + b }')
    count[$cat]=$(( ${count[$cat]:-0} + 1 ))
done <<< "$data"

echo "columns: $ncols"
for cat in "${!total[@]}"; do
    echo "$cat: n=${count[$cat]} sum=${total[$cat]}"
done | sort
grand=0
for v in "${total[@]}"; do
    grand=$(echo "$grand + $v" | bc)
done
echo "grand total: $grand"
