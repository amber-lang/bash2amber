#!/bin/bash
alpha() { echo "A:$1"; }
beta() { echo "B:$1"; }
for name in alpha beta; do
  $name "item"
done
out=$(alpha x)$(beta y)
echo "$out"
