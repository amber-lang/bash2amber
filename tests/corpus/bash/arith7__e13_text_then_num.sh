#!/bin/bash
v=abc
echo "v=$v"
v=$(( 5 * 3 ))
echo "v=$v"
v=$v.5
echo "v=$v"
w=10
w+=5
echo "w=$w"
(( w += 2 ))
echo "w=$w"
w=$w"0"
echo "w=$w"
echo "sum=$(( w + 1 ))"
