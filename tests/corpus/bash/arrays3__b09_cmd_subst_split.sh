#!/bin/bash
files=($(printf '%s\n' "one two" "three" | tr ' ' '\n'))
echo "n=${#files[@]}"
echo "${files[1]}"
IFS=$'\n' lines=($(printf '%s\n' "a b" "c d"))
echo "n=${#lines[@]} [${lines[0]}]"
