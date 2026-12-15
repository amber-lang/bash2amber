#!/bin/bash
arr=(a b c d e)
i=0
arr[$((i+=1))]=Z
echo "${arr[*]} $i"
