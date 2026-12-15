#!/bin/bash
set -e
count=0
for f in a b c; do
  count=$((count+1)) && echo "item $f $count"
  [ "$f" = b ] || echo "not b"
done
echo "still alive"
false || echo "or branch"
echo "end"
