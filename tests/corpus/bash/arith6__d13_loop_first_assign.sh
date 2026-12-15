#!/bin/bash
nums="4 9 16 25"
for n in $nums; do
    root=$n
    (( root = root * 0 + 1 ))
done
echo "root=$root"
sum=0
for n in $nums; do
    sq=$(( n * n ))
    sum=$(( sum + sq ))
done
echo "sq=$sq sum=$sum"
