#!/bin/bash
declare -a arr=("x y" 'q"z')
printf '%s\n' "${arr[@]@Q}"
echo "${arr[0]@a}"
