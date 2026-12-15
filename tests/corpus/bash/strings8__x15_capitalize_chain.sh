#!/bin/bash
cap() { local w=$1; printf '%s%s\n' "${w:0:1}" "${w:1}"; }
cap hello
cap "éclair"
s="the quick brown fox"
out=""
for w in $s; do out+="$(cap "$w") "; done
echo "${out% }"
