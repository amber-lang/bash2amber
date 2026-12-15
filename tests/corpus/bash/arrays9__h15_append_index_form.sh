#!/bin/bash
arr=(a)
arr+=([5]=f)
echo "${#arr[@]}"
echo "${!arr[@]}"
echo "${arr[5]}"
