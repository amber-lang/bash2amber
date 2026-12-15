#!/bin/bash
n=0; m=10
until [ "$n" -ge 3 ] || [[ $m -lt 0 ]]; do
  n=$((n+1)); m=$((m-4))
  echo "n=$n m=$m"
done
until ! [ "$n" -lt 5 ]; do n=$((n+1)); done
echo "final $n"
