#!/bin/bash
orig=(one "two words" three)
copy=("${orig[@]}")
copy[1]="changed"
echo "orig: ${orig[1]}"
echo "copy: ${copy[1]}"
combined=("${orig[@]}" "${copy[@]}")
echo "combined ${#combined[@]}"
