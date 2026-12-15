#!/bin/bash
declare -ia nums=(1+1 2*3 10/4)
nums[3]="7-2"
nums+=(4*4)
for x in "${nums[@]}"; do echo -n "$x "; done
echo
echo "${#nums[@]} ${nums[-1]}"
