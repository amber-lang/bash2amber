#!/bin/bash
for f in one two three; do
  if [ "$f" = two ]; then found=$f; fi
  last=$f
done
echo "found=${found:-none} last=$last"
n=0
while [ $n -lt 3 ]; do
  n=$((n+1))
  tag="t$n"
done
echo "tag=$tag n=$n"
for x in a; do
  unset_me=1
done
unset unset_me
echo "u=${unset_me-gone}"
