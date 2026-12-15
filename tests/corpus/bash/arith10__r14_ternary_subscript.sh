#!/bin/bash
arr=(zero one two)
i=0
echo "${arr[(i>0)?1:0]} ${arr[(i==0)?2:1]}"
i=3
echo "${arr[i>2 ? 0 : 1]}"
