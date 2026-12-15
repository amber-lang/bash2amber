#!/bin/bash
declare -A m
k="my key"
m["$k"]=1
m[other]=2
echo "${m[$k]}"
echo "${#m[@]}"
