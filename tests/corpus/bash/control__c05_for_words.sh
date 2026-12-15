#!/bin/bash
fruits="apple banana cherry"
for f in $fruits; do
  echo "fruit=$f"
done
for w in one "two three" four; do
  echo "[$w]"
done
