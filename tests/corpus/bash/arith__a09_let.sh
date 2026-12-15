#!/bin/bash
let "a = 4 + 5"
echo $a
let b=a*2
echo $b
let a+=1 b-=10
echo "$a $b"
let "c = a > b ? a : b"
echo $c
let x=0
echo "x=$x"
