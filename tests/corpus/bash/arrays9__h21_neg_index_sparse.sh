#!/bin/bash
arr=(a b c)
unset 'arr[2]'
echo "${arr[-1]}"
echo "${arr[-2]}"
