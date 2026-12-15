#!/bin/bash
# Grade book: reads a fixed roster, computes averages, letters and a histogram
declare -A scores
declare -a names=()

load() {
    local name rest
    while IFS=: read -r name rest; do
        [[ -z $name || $name == \#* ]] && continue
        names+=("$name")
        scores[$name]=$rest
    done <<'DATA'
# name:scores
alice:90 85 77
bob:60 72 58 65
carol:100 95
dan:
erin:88 91 79 84 90
DATA
}

letter() {
    local avg=$1
    if (( avg >= 90 )); then echo A
    elif (( avg >= 80 )); then echo B
    elif (( avg >= 70 )); then echo C
    elif (( avg >= 60 )); then echo D
    else echo F
    fi
}

load
total_all=0; n_all=0
declare -A hist=()
for n in "${names[@]}"; do
    read -ra s <<< "${scores[$n]}"
    if (( ${#s[@]} == 0 )); then
        printf '%-6s %s\n' "$n" "no scores"
        continue
    fi
    sum=0; min=101; max=-1
    for v in "${s[@]}"; do
        (( sum += v ))
        (( v < min )) && min=$v
        (( v > max )) && max=$v
    done
    avg=$(( sum / ${#s[@]} ))
    L=$(letter "$avg")
    hist[$L]=$(( ${hist[$L]:-0} + 1 ))
    printf '%-6s n=%d avg=%3d min=%3d max=%3d grade=%s\n' "$n" "${#s[@]}" "$avg" "$min" "$max" "$L"
    total_all=$(( total_all + sum )); n_all=$(( n_all + ${#s[@]} ))
done

echo "overall: $(( total_all / n_all )) over $n_all scores"
for g in A B C D F; do
    printf '%s %s\n' "$g" "$(printf '#%.0s' $(seq 1 "${hist[$g]:-0}"))"
done
