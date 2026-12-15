#!/bin/bash
c=1
(( x = c ? 10 : 20 ))
echo "x=$x"
c=0
(( y = c ? 10 : 20 ))
echo "y=$y"
z=$(( c ? 1 : c + 5 ))
echo "z=$z"
