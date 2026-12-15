#!/bin/bash
k=2
arr=(zero one two three)
echo "${arr[k]} ${arr[k-1]} ${arr[$k]} ${arr["$k"]}"
echo "${arr[@]:k:2}"
