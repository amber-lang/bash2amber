#!/bin/bash
for i in 1 2 3; do
  if [ "$i" = 2 ]; then break; fi
done
echo "after: $i"
