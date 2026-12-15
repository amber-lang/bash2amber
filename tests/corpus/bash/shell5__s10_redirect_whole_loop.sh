#!/bin/bash
for i in 1 2 3; do
  echo "line $i"
  echo "err $i" >&2
done > out.txt 2> err.txt
echo "out:"; cat out.txt
echo "err:"; cat err.txt
