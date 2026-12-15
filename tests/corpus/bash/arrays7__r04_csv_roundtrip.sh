#!/bin/bash
line="alpha,beta,,gamma"
IFS=, read -ra fields <<< "$line"
echo "n=${#fields[@]}"
for f in "${fields[@]}"; do printf '[%s]' "$f"; done; echo
fields+=("delta")
(IFS=,; echo "${fields[*]}")
joined=$(IFS=';'; echo "${fields[*]}")
echo "$joined"
