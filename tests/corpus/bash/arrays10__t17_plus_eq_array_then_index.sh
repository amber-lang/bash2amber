#!/bin/bash
declare -a arr
arr+=(a b)
arr+=("c d")
arr[1]+=X
echo "${#arr[@]}"
printf '[%s]\n' "${arr[@]}"
