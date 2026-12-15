#!/bin/bash
nums=(5 6 7)
for ((idx = 0; idx < ${#nums[@]}; idx++)); do :; done
echo "idx=$idx"
echo "last=${nums[idx-1]}"
