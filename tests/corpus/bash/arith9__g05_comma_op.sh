#!/bin/bash
(( a = 1, b = 2 ))
echo "a=$a b=$b"
v=$(( a = 5, a * 2 ))
echo "v=$v a=$a"
for (( i = 0, j = 10; i < j; i += 3, j -= 3 )); do
  echo "i=$i j=$j"
done
