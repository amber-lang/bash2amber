#!/bin/bash
vals=(10 20 35 50)
for ((i = 0; i < ${#vals[@]} - 1; i++)); do
  d=$(( vals[i+1] - vals[i] ))
  echo "gap $i: ${vals[$i]} -> ${vals[i+1]} = $d"
done
