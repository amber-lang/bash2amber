#!/bin/bash
text=$'one\ntwo'
n=0
while read -r line; do
  n=$((n+1))
  echo "[$n] $line"
done <<< "$text"
echo "lines=$n"
if read -r nothing <<< ""; then echo "read ok"; else echo "read empty rc=$?"; fi
