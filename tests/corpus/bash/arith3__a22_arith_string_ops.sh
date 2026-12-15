#!/bin/bash
s="abc"
echo $(( ${#s} * 3 ))
n=0
for f in a b c d; do n=$((n+1)); done
echo "n=$n"
printf -v pad "%05d" $((n * 7))
echo "$pad"
printf '%x %o\n' $(( 255 )) 8
