#!/bin/bash
for ((i=0, j=5; i<j; i++, j--)); do
  echo "i=$i j=$j"
done
echo "final $i $j"
