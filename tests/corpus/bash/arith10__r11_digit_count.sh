#!/bin/bash
n=$((2**20))
echo "$n has ${#n} digits"
m=$(( n * 1000 ))
echo "len=${#m} val=$m"
