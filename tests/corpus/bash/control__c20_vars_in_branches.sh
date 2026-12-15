#!/bin/bash
mode=${1:-fast}
if [ "$mode" = fast ]; then
  result="quick"
  level=1
else
  result="slow"
  level=9
fi
echo "result=$result level=$level"
found=""
for item in a b c d; do
  if [ "$item" = c ]; then
    found=$item
    break
  fi
done
echo "found=$found item=$item"
