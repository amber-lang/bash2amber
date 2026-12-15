#!/bin/bash
printf 'one\0two\0three' > nul.bin
mapfile -d '' -t parts < nul.bin
echo "count=${#parts[@]}"
for p in "${parts[@]}"; do echo "<$p>"; done
