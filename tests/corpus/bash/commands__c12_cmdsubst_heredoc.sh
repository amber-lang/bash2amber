#!/bin/bash
text=$(cat <<EOF
line one
line two
EOF
)
echo "got: $text"
echo "lines: $(echo "$text" | wc -l | tr -d ' ')"
