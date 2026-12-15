#!/bin/bash
# Group words into anagram classes using a sorted-letter key.

words=(listen silent enlist google tinsel banana inlets gooegl nab ban)

sort_letters() {
    local w=$1 i c
    local -a chars=()
    for ((i = 0; i < ${#w}; i++)); do
        chars+=("${w:i:1}")
    done
    printf '%s\n' "${chars[@]}" | sort | tr -d '\n'
}

declare -A groups
declare -a order=()

for w in "${words[@]}"; do
    key=$(sort_letters "$w")
    if [[ -z ${groups[$key]+set} ]]; then
        order+=("$key")
        groups[$key]=$w
    else
        groups[$key]+=" $w"
    fi
done

multi=0
for key in "${order[@]}"; do
    members=(${groups[$key]})
    echo "$key (${#members[@]}): ${groups[$key]}"
    if (( ${#members[@]} > 1 )); then
        ((multi++))
    fi
done

echo "classes=${#order[@]} multi=$multi"
longest=""
for key in "${order[@]}"; do
    if (( ${#key} > ${#longest} )); then
        longest=$key
    fi
done
echo "longest key: $longest"
