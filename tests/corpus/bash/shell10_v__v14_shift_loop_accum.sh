#!/bin/bash
set -- 1 2 3 4
sum=0
while (( $# )); do
  sum=$(( sum + $1 ))
  shift 2 2>/dev/null || shift
done
echo "sum=$sum left=$#"
