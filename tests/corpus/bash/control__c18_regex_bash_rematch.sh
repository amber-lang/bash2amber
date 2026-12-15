#!/bin/bash
s="key=value42"
if [[ $s =~ ^([a-z]+)=([a-z]+)([0-9]+)$ ]]; then
  echo "full: ${BASH_REMATCH[0]}"
  echo "k: ${BASH_REMATCH[1]}"
  echo "v: ${BASH_REMATCH[2]}"
  echo "n: ${BASH_REMATCH[3]}"
fi
re='^[0-9]+$'
for x in 12 ab; do
  if [[ $x =~ $re ]]; then echo "$x numeric"; else echo "$x not"; fi
done
if [[ "no" =~ ^yes$ ]]; then echo bad; else echo "no match ok"; fi
