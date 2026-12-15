#!/bin/bash
let "x = 0"
echo "st=$?"
let "x = 5 % 3"; echo "x=$x st=$?"
if let "x == 2"; then echo "two"; fi
let "y = x << 3" "w = y >> 1"
echo "$y $w"
