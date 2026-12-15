#!/bin/bash
x=" 5 "
echo "a=$(( x + 1 ))"
y="+8"
echo "b=$(( y * 2 ))"
z="-0"
echo "c=$(( z - 1 ))"
w="0x10"
echo "d=$(( w + 1 ))"
if [ "$x" -eq 5 ]; then echo "test ok"; fi
if [ "$y" -eq 8 ]; then echo "plus test ok"; fi
