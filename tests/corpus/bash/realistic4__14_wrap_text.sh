#!/bin/bash
# Word-wrap and justify paragraphs to a fixed width
width=28
text="The quick brown fox jumps over the lazy dog. Bash arrays make it easy to juggle words, but splitting on spaces needs care with   extra   spaces."

wrap() {
    local width=$1; shift
    local line="" word
    local -a words
    read -r -a words <<< "$*"
    for word in "${words[@]}"; do
        if [ -z "$line" ]; then
            line=$word
        elif [ $(( ${#line} + 1 + ${#word} )) -le "$width" ]; then
            line="$line $word"
        else
            printf '%s\n' "$line"
            line=$word
        fi
    done
    [ -n "$line" ] && printf '%s\n' "$line"
}

justify() {
    local line=$1 w=$2
    local -a parts
    IFS=' ' read -r -a parts <<< "$line"
    local gaps=$(( ${#parts[@]} - 1 ))
    if [ "$gaps" -le 0 ]; then
        printf '%s\n' "$line"
        return
    fi
    local extra=$(( w - ${#line} ))
    local out="" i pad
    for ((i = 0; i < ${#parts[@]}; i++)); do
        out+=${parts[i]}
        if [ "$i" -lt "$gaps" ]; then
            pad=$(( extra / gaps + (i < extra % gaps ? 1 : 0) ))
            out+=$(printf '%*s' $((pad + 1)) '')
        fi
    done
    printf '|%s|\n' "$out"
}

mapfile -t lines < <(wrap "$width" "$text")
for l in "${lines[@]}"; do
    justify "$l" "$width"
done
echo "lines: ${#lines[@]}"
