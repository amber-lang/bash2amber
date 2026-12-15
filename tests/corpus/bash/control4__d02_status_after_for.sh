#!/bin/bash
for i in 1 2; do
  [ "$i" -eq 2 ] && false
done
echo "for1=$?"
for i in 1 2; do
  :
  test "$i" = 3
done
echo "for2=$?"
for i in a b; do false; done; echo "for3=$?"
