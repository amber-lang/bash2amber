#!/bin/bash
get() { echo $(( $1 * 2 )); }
v=$(( $(get 3) + $(get $(get 2)) ))
echo "v=$v"
arr=(10 20 30)
idx=1
echo "elem=$(( arr[idx] + arr[idx+1] ))"
echo "cnt=$(( ${#arr[@]} * 100 + ${#arr[0]} ))"
