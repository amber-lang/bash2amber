#!/bin/bash
a=5
b=$[ a * 2 + 1 ]
c=$[b - a]
echo "$a $b $c $[ (a + b) * c ]"
arr=(1 2 3)
echo "$[ arr[1] + arr[2] ]"
