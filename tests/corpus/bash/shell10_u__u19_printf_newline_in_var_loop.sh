#!/bin/bash
list=$(printf 'z\ny\nx')
n=0
for item in $list; do n=$((n+1)); done
echo "items=$n"
while IFS= read -r item; do echo "<$item>"; done < <(printf '%s\n' "$list")
