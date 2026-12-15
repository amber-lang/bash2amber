#!/bin/bash
idx=(2 0 1)
arr=(x y z)
echo "${arr[idx[1]]}"
for i in "${idx[@]}"; do printf '%s ' "${arr[arr[0]==x ? i : 0]}"; done
echo
