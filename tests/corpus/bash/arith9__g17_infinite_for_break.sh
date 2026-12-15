#!/bin/bash
n=0
for (( ;; )); do
  n=$(( n + 3 ))
  (( n > 10 )) && break
done
echo "n=$n"
