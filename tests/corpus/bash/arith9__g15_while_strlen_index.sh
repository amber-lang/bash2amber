#!/bin/bash
s="a1b22c"
i=0; digits=0
while (( i < ${#s} )); do
  c=${s:i:1}
  case $c in
    [0-9]) digits=$(( digits + 1 )) ;;
  esac
  i=$(( i + 1 ))
done
echo "digits=$digits len=${#s} last=$i"
