#!/bin/bash
a=7; b=3
expr $a + $b
expr $a \* $b
expr $a - $a
r=$?
echo "status=$r"
n=$(expr $a / $b)
echo "q=$n"
expr 10 % 4
echo "len=$(expr length "hello world")"
