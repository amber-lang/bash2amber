#!/bin/bash
names=(zero one two three four)
text="3"
echo "${names[text]}"
read -r k <<< "1"
names[k]="uno"
echo "${names[k]} ${names[1]}"
key=$(echo "4" | tr -d ' ')
echo "${names[$key]}"
for pos in 0 2; do
  idx="$pos"
  printf '%s|' "${names[idx]}"
done
echo
