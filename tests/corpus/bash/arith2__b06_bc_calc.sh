#!/bin/bash
x=$(echo "2 + 3 * 4" | bc)
echo "$x"
y=$(echo "scale=2; 10 / 4" | bc)
echo "$y"
n=$(echo "17 % 5" | bc)
echo $(( n + 1 ))
