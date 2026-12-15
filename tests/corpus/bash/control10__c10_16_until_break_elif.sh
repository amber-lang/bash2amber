#!/bin/bash
n=0 state=start
until [ "$state" = end ]; do
  n=$((n+1))
  if [ "$state" = start ]; then
    state=mid
  elif [ "$n" -gt 4 ]; then
    state=end
  elif [ "$state" = mid ]; then
    state=late
  else
    break
  fi
  echo "n=$n state=$state"
done
echo "final=$state n=$n"
