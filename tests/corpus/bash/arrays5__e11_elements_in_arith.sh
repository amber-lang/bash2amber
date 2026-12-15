#!/bin/bash
v=(4 9 2)
total=$(( v[0] + v[1] * v[2] ))
echo "total=$total"
if (( v[2] < v[0] )); then echo "small third"; fi
v[1]=$(( v[1] - 5 ))
echo "now ${v[1]}"
(( v[0]++ ))
echo "v0=${v[0]}"
