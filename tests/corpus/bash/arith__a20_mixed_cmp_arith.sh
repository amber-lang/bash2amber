#!/bin/bash
x=-3
y=0
if [ $x -lt $y ]; then echo "neg"; fi
if (( x < y )); then echo "neg2"; fi
if (( x * x == 9 )); then echo "sq9"; fi
r=$(( x > 0 ? 1 : (x < 0 ? -1 : 0) ))
echo "sign=$r"
echo $(( (x + 10) % 4 ))
echo $(( -x ** 2 ))
echo $(( 2 ** 3 ** 2 ))
