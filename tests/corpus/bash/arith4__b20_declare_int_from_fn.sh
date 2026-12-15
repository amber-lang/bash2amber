#!/bin/bash
declare -i acc=0
add() { acc+=$1; }
add 4
add 6
echo "acc=$acc"
acc=acc*2
echo "acc=$acc"
