#!/bin/bash
touch x1 x2
arr=('x*' 'literal*')
echo "${arr[@]}"
for e in "${arr[@]}"; do echo "[$e]"; done
echo "${arr[0]}" | wc -w
