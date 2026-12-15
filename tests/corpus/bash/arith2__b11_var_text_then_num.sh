#!/bin/bash
v=hello
echo "v=$v"
v=12
echo $(( v + 1 ))
v=$(( v * 2 ))
echo "v=$v"
if (( v > 20 )); then echo big; fi
v=abc
echo "v=$v"
v=7
echo $(( v % 4 ))
