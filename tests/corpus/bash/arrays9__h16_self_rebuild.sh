#!/bin/bash
arr=(a b)
arr=("${arr[@]}" c)
arr=("${arr[@]:1}")
echo "${arr[*]} ${#arr[@]}"
