#!/bin/bash
rows=$'name=ann\nage=31\n\nname=bob\nage=27'
n=0
while IFS='=' read -r key val; do
  [[ -z $key ]] && { n=$((n+1)); continue; }
  printf '%s:%s;' "$key" "$val"
done <<< "$rows"
echo; echo "blank-seen=$n"
