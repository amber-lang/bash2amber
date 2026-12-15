#!/bin/bash
arr=(10 20 30)
arr[1]=$((arr[1] + 5))
echo "${arr[1]}"
