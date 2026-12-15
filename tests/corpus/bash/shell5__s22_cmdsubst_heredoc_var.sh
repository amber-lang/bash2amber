#!/bin/bash
label() { echo "L$1"; }
msg=$(cat <<EOF
header: $(label 1)
sum: $((3 + 4))
EOF
)
echo "$msg"
echo "lines: $(printf '%s\n' "$msg" | wc -l)"
