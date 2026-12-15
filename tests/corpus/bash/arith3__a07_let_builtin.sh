#!/bin/bash
let "n = 4 * 5"
echo "n=$n"
let n+=2 m=n/3
echo "n=$n m=$m"
let "k = n % 7" && echo "k=$k"
let x=0 || echo "x is zero"
