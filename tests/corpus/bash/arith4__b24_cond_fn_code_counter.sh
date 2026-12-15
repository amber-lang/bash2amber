#!/bin/bash
count=0
more() { (( count++ < 3 )); }
while more; do
  echo "count=$count"
done
echo "end=$count"
