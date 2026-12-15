#!/bin/bash
read -r -a nums <<< "12 7 30 2"
best=0
for idx in "${!nums[@]}"; do
  if (( nums[idx] > nums[best] )); then best=$idx; fi
done
echo "best index=$best value=$(( nums[best] ))"
[ "${nums[1]}" -lt "${nums[0]}" ] && echo "7 < 12"
