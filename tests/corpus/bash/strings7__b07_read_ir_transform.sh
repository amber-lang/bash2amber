#!/bin/bash
src=$'  alpha  \n\tbeta\n gamma \n'
out=""
while IFS= read -r line; do
    t=${line#"${line%%[![:space:]]*}"}
    t=${t%"${t##*[![:space:]]}"}
    out+="<$t>"$'\n'
done <<< "$src"
printf '%s' "$out"
