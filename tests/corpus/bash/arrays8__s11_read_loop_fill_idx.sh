#!/bin/bash
names=()
while IFS=: read -r user uid rest; do
  names[${#names[@]}]="$user"
  [ "$uid" -gt 100 ] && names+=("big:$user")
done <<'DATA'
root:0:x
ann:1001:y
bob:50:z
cy:2000:w
DATA
echo "${#names[@]}"
for n in "${names[@]}"; do echo "- $n"; done
