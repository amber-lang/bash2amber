#!/bin/bash
nums=(10 9 100 1)
strs=(10 9 100 1)
echo "nums max:"
m=${nums[0]}
for n in "${nums[@]}"; do (( n > m )) && m=$n; done
echo "$m"
echo "strs max:"
m=${strs[0]}
for s in "${strs[@]}"; do [[ $s > $m ]] && m=$s; done
echo "$m"
