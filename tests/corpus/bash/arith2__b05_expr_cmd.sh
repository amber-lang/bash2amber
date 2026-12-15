#!/bin/bash
a=12
b=5
expr $a + $b
expr $a \* $b
r=$(expr $a / $b)
echo "r=$r"
echo "m=$(expr $a % $b)"
if [ $(expr $a - $b) -eq 7 ]; then echo seven; fi
expr 3 '>' 2
