#!/bin/bash
first="John"
last="Smith Jr"
read -r a b <<< "$first $last"
echo "a=$a b=$b"
tr 'a-z' 'A-Z' <<< "$first"
x='quoted "x" here'
wc -w <<< "$x" | tr -d ' '
IFS=, read -ra parts <<< "$first,$last,z"
echo "n=${#parts[@]} last=${parts[-1]}"
