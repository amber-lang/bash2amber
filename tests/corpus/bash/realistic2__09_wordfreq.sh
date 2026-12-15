#!/bin/bash
# Word-frequency counter with stopword filtering and top-N output
declare -A FREQ
TOTAL=0
UNIQUE=0
STOP="the a an of and to in is it"

is_stop() {
    local w
    for w in $STOP; do
        [ "$1" = "$w" ] && return 0
    done
    return 1
}

normalize() {
    local t
    t=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z' '\n')
    printf '%s\n' "$t"
}

count_words() {
    local word
    while read -r word; do
        [ -z "$word" ] && continue
        is_stop "$word" && continue
        if [[ -z ${FREQ[$word]} ]]; then
            UNIQUE=$((UNIQUE + 1))
        fi
        FREQ[$word]=$(( ${FREQ[$word]:-0} + 1 ))
        TOTAL=$((TOTAL + 1))
    done
}

top_n() {
    local n=$1 line count word
    while IFS=' ' read -r count word; do
        printf '%3d  %s\n' "$count" "$word"
    done < <(
        for word in "${!FREQ[@]}"; do
            echo "${FREQ[$word]} $word"
        done | sort -k1,1nr -k2,2 | head -n "$n"
    )
}

TEXT="The quick brown fox jumps over the lazy dog. The dog sleeps; the fox runs!
A fox is quick, and a dog is lazy. It is what it is."

normalize "$TEXT" | count_words

echo "total=$TOTAL unique=$UNIQUE"
top_n 5

if [ -n "${FREQ[fox]}" ]; then
    echo "fox appears ${FREQ[fox]} times"
fi

printf '%s\n' "${!FREQ[@]}" | sort | tr '\n' ' ' | fold -s -w 40
echo

longest=""
for w in "${!FREQ[@]}"; do
    if (( ${#w} > ${#longest} )); then
        longest=$w
    fi
done
echo "longest: $longest (${#longest})"
