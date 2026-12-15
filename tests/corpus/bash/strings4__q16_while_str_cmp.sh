#!/bin/bash
s="abc"
i=0
while [[ "$s" != "abcd" && $i -lt 3 ]]; do
  echo "iter $i s=$s"
  s+="d"
  i=$((i+1))
done
echo "final=$s"
