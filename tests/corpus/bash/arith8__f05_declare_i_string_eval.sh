#!/bin/bash
declare -i n
n="3+4"
echo "$n"
n+=5
echo "$n"
declare -i m=n*2
echo "$m"
m=m/3
echo "$m"
