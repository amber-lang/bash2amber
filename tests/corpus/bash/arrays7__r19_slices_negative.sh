#!/bin/bash
arr=(10 20 30 40 50)
echo "${arr[*]:1:2}"
echo "${arr[@]: -2}"
echo "${arr[*]: -3:2}"
n=2
echo "${arr[@]:n}"
echo "${arr[@]:0:n+1}"
