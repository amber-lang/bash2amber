#!/bin/bash
stack=(one two three)
echo "last1: ${stack[-1]}"
echo "last2: ${stack[${#stack[@]}-1]}"
n=${#stack[@]}
echo "last3: ${stack[n-1]}"
unset 'stack[-1]'
echo "after: ${stack[*]} (${#stack[@]})"
