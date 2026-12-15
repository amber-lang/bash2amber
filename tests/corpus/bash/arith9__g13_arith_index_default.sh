#!/bin/bash
arr=(alpha beta gamma delta)
i=1
echo "${arr[$((i + 1))]} ${arr[i-1]} ${arr[ i*3 - 3 ]}"
echo "${arr[$(( ${#arr[@]} - 1 ))]}"
