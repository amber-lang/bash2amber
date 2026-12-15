#!/bin/bash
q="go"
n=0
while [ "$q" = "go" ]; do
  n=$((n+1))
  if [ $n -ge 2 ]; then q="stop"; fi
done
echo "n=$n q=$q"
