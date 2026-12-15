#!/bin/bash
a=apple
b=banana
i=0
while [[ $a < $b && $i -lt 4 ]]; do
  echo "$a < $b"
  a=${a}z
  b=${b:0:2}
  i=$((i+1))
done
echo "done $a $b"
