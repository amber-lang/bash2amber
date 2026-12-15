#!/bin/bash
line="alpha,beta,,gamma"
IFS=, read -ra parts <<< "$line"
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
read -r first rest <<< "one two three"
echo "$first|$rest"
