#!/bin/bash
arr=($'x\ty' $'z\nw')
printf '%s|' "${arr[@]}"
echo
echo "${#arr[1]}"
