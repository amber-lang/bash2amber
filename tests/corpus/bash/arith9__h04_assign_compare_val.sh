#!/bin/bash
a=4
r=$(( a > 3 ))
s=$(( a == 5 ))
t=$(( a != 5 && a < 10 ))
echo "$r $s $t"
