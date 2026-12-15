#!/bin/bash
i=2
s="abcdefgh"
echo "pair: ${s:$((i+1)):2}"
echo "len: $((${#s} * 2)) chars"
msg="index $((i*3)) of $s"
echo "$msg"
echo "${s:i:$((i*2))}"
