#!/bin/bash
v=255
for m in 15 3; do
  (( v &= m ))
done
echo "v=$v"
