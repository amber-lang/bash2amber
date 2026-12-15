#!/bin/bash
a=4
b=9
echo $(( a > b ? a : b ))
echo $(( a < b ? a * 10 : b * 10 ))
m=$(( a == 4 ? 100 : 200 ))
echo "$m"
