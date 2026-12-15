#!/bin/bash
nums=(3 8 1 9)
echo $(( nums[0] + nums[1] ))
total=0
for i in 0 1 2 3; do
  total=$(( total + nums[i] ))
done
echo "total=$total"
nums[2]=$(( nums[2] * 10 ))
echo "${nums[2]}"
idx=3
echo $(( nums[idx] - nums[idx - 1] ))
