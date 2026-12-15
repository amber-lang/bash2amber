#!/bin/bash
check() { [ "$1" -gt 3 ]; }
score=0
for i in 1 5 7; do
  check $i && score=$((score + i))
  echo "i=$i score=$score"
done
echo $(( $(check 2; echo $?) + 10 ))
