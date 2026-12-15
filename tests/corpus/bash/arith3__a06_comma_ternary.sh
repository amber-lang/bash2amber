#!/bin/bash
x=$(( a = 3, b = 4, a * b ))
echo "x=$x a=$a b=$b"
m=$(( a > b ? a : b ))
echo "max=$m"
(( c = a + b, d = c * 2 ))
echo "c=$c d=$d"
