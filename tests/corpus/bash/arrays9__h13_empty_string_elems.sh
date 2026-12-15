#!/bin/bash
arr=("" a "" b)
echo "${#arr[@]}"
for x in "${arr[@]}"; do printf '[%s]' "$x"; done
echo
echo "${#arr[0]} ${#arr[2]}"
