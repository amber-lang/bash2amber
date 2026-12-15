#!/bin/bash
i=0
total=0
while [ "$i" -lt 6 ]; do
  i=$(expr $i + 1)
  if [ $(expr $i % 2) -eq 0 ]; then
    total=$(expr $total + $i \* 3)
  fi
done
echo "i=$i total=$total"
