#!/bin/bash
arr=(one two three)
echo "${arr[-1]} ${arr[-3]}"
i=-2
echo "${arr[i]}"
arr[-1]=THREE
echo "${arr[*]}"
