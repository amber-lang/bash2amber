#!/bin/bash
data=(4 19 -2 33 8)
max=${data[0]}
min=${data[0]}
for v in "${data[@]:1}"; do
  (( v > max )) && max=$v
  (( v < min )) && min=$v
done
echo "max=$max min=$min"
