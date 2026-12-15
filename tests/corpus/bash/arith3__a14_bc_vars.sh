#!/bin/bash
r=5
area=$(echo "scale=3; 3.14159 * $r * $r" | bc)
echo "area=$area"
q=$(echo "100 / 7" | bc)
echo "q=$q"
echo "2^16 = $(echo '2^16' | bc)"
p=$(bc <<< "17 * 3")
echo $(( p - 1 ))
