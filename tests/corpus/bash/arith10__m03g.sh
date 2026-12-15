#!/bin/bash
arr=(a b c d e)
i=1
arr[i]=Z
arr[$((i*2))]=Y
echo "${arr[*]} $i"
