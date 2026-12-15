#!/bin/bash
name="box"
block="$(cat <<EOF2
Name: $name
  indented \$literal
EOF2
)"
echo "$block"
echo "lines=$(printf '%s\n' "$block" | wc -l)"
