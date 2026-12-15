#!/bin/bash
arr=(zero one two three four)
mode=$1
if [ -z "$mode" ]; then
  start=1
elif [ "$mode" = wide ]; then
  start=2
fi
idx=$((start + 1))
echo "start=$start idx=$idx val=${arr[idx]}"
echo "next=${arr[start+2]}"
