#!/bin/bash
x=17
(( x %= 5 ))
y=$x
(( y <<= 3 ))
(( y |= 1 ))
(( y &= 0xf ))
echo "x=$x y=$y"
