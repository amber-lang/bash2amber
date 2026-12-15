#!/bin/bash
for k in a b; do
  if [ "$k" = a ]; then h=1; fi
  echo "k=$k h=${h-missing}"
done
