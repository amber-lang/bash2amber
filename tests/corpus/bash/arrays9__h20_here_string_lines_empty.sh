#!/bin/bash
arr=()
while IFS= read -r l; do arr+=("[$l]"); done <<< "$(printf 'x y\n\n z')"
printf '%s\n' "${arr[@]}"
