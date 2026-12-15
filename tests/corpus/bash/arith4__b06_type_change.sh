#!/bin/bash
v=5
echo $(( v + 1 ))
v="abc"
echo "v=$v"
v=$(( ${#v} * 2 ))
echo "v=$v"
v+=7
echo "v=$v"
echo $(( v + 1 ))
