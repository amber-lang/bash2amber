#!/bin/bash
arr=(a b c d e)
i=0
echo "${arr[i++]} ${arr[i++]} i=$i"
arr[$((i+=1))]=Z
echo "${arr[*]} i=$i"
