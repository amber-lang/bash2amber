#!/bin/bash
arr=(2 0 1)
names=(zero one two)
echo "${arr[arr[0]]}"
echo "${names[arr[1]]}"
echo "${names[${arr[2]}]}"
arr[arr[1]]=9
echo "${arr[*]}"
