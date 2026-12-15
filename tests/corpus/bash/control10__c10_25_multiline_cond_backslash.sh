#!/bin/bash
a="x" b=""
if [ -n "$a" ] \
   && [ -z "$b" ] \
   || false; then
  echo "cond ok"
fi
n=0
while [ "$n" -lt 2 ] &&
      [ "$a" = x ]; do
  n=$((n+1)); echo "n=$n"
done
