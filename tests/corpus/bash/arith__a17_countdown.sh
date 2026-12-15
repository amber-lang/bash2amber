#!/bin/bash
for ((i = 3; i >= 1; i--)); do
  echo "T-$i"
done
echo liftoff
for ((x = -2; x <= 2; x++)); do echo -n "$x "; done; echo
