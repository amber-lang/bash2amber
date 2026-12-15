#!/bin/bash
line="red,green,,blue"
IFS=, read -ra colors <<< "$line"
echo "n=${#colors[@]}"
for c in "${colors[@]}"; do echo "[$c]"; done
