#!/bin/bash
x=1
for i in 1 2 3 4 5; do x=$(( x << i )); done
echo "x=$x"
echo $(( 1 << 62 ))
big=9000000000
echo $(( big * 3 ))
echo $(( big / 1000 ))
