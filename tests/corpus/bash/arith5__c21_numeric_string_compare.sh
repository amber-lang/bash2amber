#!/bin/bash
v1="010"; v2="10"
if (( v1 == v2 )); then echo "arith equal"; fi
if [[ $v1 == "$v2" ]]; then echo "string equal"; else echo "string differ"; fi
if [ "$v1" -eq "$v2" ]; then echo "test equal"; fi
x=" 5 "
echo "x+1=$(( x + 1 ))"
y=08
echo "y+1=$(( 10#$y + 1 ))"
