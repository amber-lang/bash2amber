#!/bin/bash
arr=("one two" three)
echo "${arr[@]@Q}"
echo "${arr[0]@Q}"
declare -p arr >/dev/null && echo "ok"
