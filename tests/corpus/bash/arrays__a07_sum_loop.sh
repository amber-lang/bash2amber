#!/bin/bash
values=(3 17 42 8 -5 100)
total=0
count=0
for v in "${values[@]}"; do
  total=$((total + v))
  count=$((count + 1))
done
echo "total=$total count=$count"
avg=$((total / count))
echo "avg=$avg"
