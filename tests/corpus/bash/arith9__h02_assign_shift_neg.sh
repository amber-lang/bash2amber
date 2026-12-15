#!/bin/bash
a=-9
b=$(( a >> 2 ))
c=$(( a << 1 ))
d=$(( a / 4 ))
e=$(( a % 4 ))
echo "$b $c $d $e"
