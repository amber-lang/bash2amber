#!/bin/bash
upper() { tr 'a-z' 'A-Z'; }
rev_words() {
    local w out=""
    for w in $1; do out="$w $out"; done
    echo "${out% }"
}
s="the quick fox"
t=$(rev_words "$s")
echo "$t" | upper
echo "$(upper <<< "$t")"
