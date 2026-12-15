#!/bin/bash
arr=(a b c d e)
arr[$((j=2))]=Z
echo "${arr[*]} $j"
