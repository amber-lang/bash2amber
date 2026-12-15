#!/bin/bash
out=()
idx=0
put() { out[idx++]="$1"; }
put red; put green; put blue
echo "idx=$idx n=${#out[@]}"
printf '%s|' "${out[@]}"; echo
