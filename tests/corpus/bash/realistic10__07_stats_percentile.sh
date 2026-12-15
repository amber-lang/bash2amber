#!/bin/bash
raw="42 7 19 88 3 15 61 23 50 9 34 77"
read -ra vals <<< "$raw"
mapfile -t sorted < <(printf '%s\n' "${vals[@]}" | sort -n)
n=${#sorted[@]}
echo "count=$n"
echo "min=${sorted[0]} max=${sorted[-1]}"

sum=0
for v in "${sorted[@]}"; do
    sum=$(( sum + v ))
done
mean10=$(( sum * 10 / n ))
echo "mean=$(( mean10 / 10 )).$(( mean10 % 10 ))"

if (( n % 2 )); then
    median=${sorted[n/2]}
else
    lo=${sorted[n/2-1]}
    hi=${sorted[n/2]}
    median=$(( (lo + hi) / 2 ))
fi
echo "median=$median"

percentile() {
    local p=$1 idx
    idx=$(( (p * (n - 1) + 50) / 100 ))
    echo "${sorted[idx]}"
}
for p in 10 25 75 90; do
    printf 'p%-3d %s\n' "$p" "$(percentile "$p")"
done

echo "top3: ${sorted[@]: -3}"
echo "middle: ${sorted[@]:4:3}"
echo "tail-after-5: ${sorted[*]:5}"

declare -A bucket
for v in "${sorted[@]}"; do
    b=$(( v / 25 * 25 ))
    (( bucket[$b]++ ))
done
for k in $(printf '%s\n' "${!bucket[@]}" | sort -n); do
    printf '%3d-%-3d %s\n' "$k" "$(( k + 24 ))" "$(printf '#%.0s' $(seq 1 "${bucket[$k]}"))"
done
