#!/bin/bash
data=(a b c d e f g h)
from=$(( 2 ))
len=$(( ${#data[@]} - 4 ))
echo "${data[@]:from:len}"
echo "${data[@]: -3:2}"
n=0
echo "${data[@]:n:1}"
echo "${data[@]:from+3}"
