#!/bin/bash
shopt -s nullglob
d=$(mktemp -d)
cd "$d" || exit 1
touch b.txt a.txt
files=(*.txt)
echo "${#files[@]} ${files[0]}"
none=(*.zzz)
echo "${#none[@]}"
cd / && rm -rf "$d"
