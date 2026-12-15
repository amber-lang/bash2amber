#!/bin/bash
letters=(a b c d e)
unset 'letters[1]'
unset 'letters[3]'
for i in "${!letters[@]}"; do
  echo "$i:${letters[$i]}"
done
echo "count=${#letters[@]}"
