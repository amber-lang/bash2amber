#!/bin/bash
printf -v row '%-6s|%4d' name 42
echo "[$row]"
printf -v "dyn" '%s' "dynamic"
echo "$dyn"
arr=()
printf -v arr[0] '%s' zero
echo "${arr[0]}"
