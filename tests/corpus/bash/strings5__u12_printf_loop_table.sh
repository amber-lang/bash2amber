#!/bin/bash
rows=("name:alice" "role:admin" "empty:")
for r in "${rows[@]}"; do
  key=${r%%:*}
  val=${r#*:}
  printf '%-8s|%-6s|\n' "$key" "${val:-none}"
done
