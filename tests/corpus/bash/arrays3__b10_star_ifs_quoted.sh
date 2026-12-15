#!/bin/bash
arr=(x y z)
IFS=-
echo "${arr[*]}"
echo "${arr[@]}"
s="${arr[*]}"
echo "len ${#s}"
unset IFS
echo "${arr[*]}"
