#!/bin/bash
str_upper() { printf '%s' "${1^^}"; }
str_reverse() {
    local s=$1 out="" i
    for (( i=${#s}-1; i>=0; i-- )); do
        out+=${s:i:1}
    done
    printf '%s\n' "$out"
}
str_trim() {
    local s="$1"
    s="${s#"${s%%[![:space:]]*}"}"
    s="${s%"${s##*[![:space:]]}"}"
    printf '%s\n' "$s"
}
str_repeat() {
    local n=$2 out=""
    while (( n-- > 0 )); do out="$out$1"; done
    printf '%s\n' "$out"
}
str_contains() {
    [[ $1 == *"$2"* ]]
}
str_upper "hello"; echo
str_reverse "abcdef"
str_trim "   padded text   " | tr -d '\n'; echo "|"
str_repeat "ab" 3
if str_contains "haystack needle" "needle"; then echo "found"; fi
if ! str_contains "abc" "z"; then echo "not found"; fi
