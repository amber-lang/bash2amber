#!/bin/bash
x=3
(( x <<= 2 ))
echo "x=$x"
(( x |= 1 ))
echo "x=$x"
(( x ^= 6 ))
echo "x=$x"
(( x %= 7 ))
echo "x=$x"
(( x -= 10 ))
echo "x=$x"
(( x *= -3 ))
echo "x=$x"
(( x >>= 1 ))
echo "x=$x"
x=$(( x / 2 ))
echo "x=$x"
