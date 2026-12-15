#!/bin/bash
data="alpha::beta::::gamma::delta"
sep="::"
rest=$data
parts=()
while [[ $rest == *"$sep"* ]]; do
  parts+=("${rest%%"$sep"*}")
  rest=${rest#*"$sep"}
done
parts+=("$rest")
for p in "${parts[@]}"; do echo "<$p>"; done
echo "n=${#parts[@]}"
