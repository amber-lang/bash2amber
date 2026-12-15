#!/bin/bash
arr=(a b c d e)
arr[$((1+2))]=Z
echo "${arr[*]}"
