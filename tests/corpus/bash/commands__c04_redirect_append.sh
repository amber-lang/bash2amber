#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
echo first > out.txt
echo second >> out.txt
echo third >>out.txt
cat out.txt
wc -l < out.txt
cd /
rm -rf "$d"
