#!/bin/bash
arr=("a b" 'c"d' "e'f" '$HOME')
printf '%s\n' "${arr[@]@Q}"
echo "${arr[1]@Q}"
