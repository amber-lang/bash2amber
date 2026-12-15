#!/bin/bash
v="file123.txt"
n=$(expr "$v" : '[a-z]*\([0-9]*\)')
echo "num=$n"
expr "$v" : '.*\.txt' 
echo "st=$?"
expr 12 : '[0-9]*'
