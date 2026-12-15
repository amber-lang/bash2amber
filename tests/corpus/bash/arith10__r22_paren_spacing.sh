#!/bin/bash
x=$((  (  3  +  4 ) * 2  ))
echo "$x"
y=$(( ( x - 1 ) / ( 2 ) ))
echo "$y"
if (( ( x > 10 ) && ( y < 10 ) )); then echo "both"; fi
