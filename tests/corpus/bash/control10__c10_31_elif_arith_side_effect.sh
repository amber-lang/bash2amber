#!/bin/bash
n=0
if (( n++ == 1 )); then echo "one"
elif (( n++ == 1 )); then echo "two"
elif (( n++ == 2 )); then echo "three"
else echo "other"; fi
echo "n=$n"
