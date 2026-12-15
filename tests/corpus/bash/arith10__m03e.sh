#!/bin/bash
arr=(a b c d e)
i=0
arr[i++]=Z
echo "${arr[*]} $i"
