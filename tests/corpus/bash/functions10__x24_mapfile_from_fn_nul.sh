#!/bin/bash
emit() { printf '%s\0' "one" "two words" "three"; }
mapfile -d '' -t parts < <(emit)
echo "n=${#parts[@]}"
for p in "${parts[@]}"; do echo "[$p]"; done
