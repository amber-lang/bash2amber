#!/bin/bash
declare -a buckets
buckets=(0 0 0)
for x in 5 8 12 9 14 7 1; do
  buckets[x % 3]+=1
done
echo "buckets: ${buckets[0]} ${buckets[1]} ${buckets[2]}"
buckets[1]+=10
echo "after: ${buckets[*]}"
