#!/bin/bash
data=$'x y\nz  w\n\nq'
arr=( $data )
echo "${#arr[@]}"
echo "${arr[*]}"
readarray -t lines <<< "$data"
echo "${#lines[@]} [${lines[2]}]"
