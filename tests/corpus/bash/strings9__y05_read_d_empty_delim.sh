#!/bin/bash
IFS= read -r -d '' doc <<'EOF2'
line one
line two
EOF2
echo "[$doc]"
