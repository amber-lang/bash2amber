#!/bin/bash
a=(p q r s)
unset 'a[1]'
echo "len ${#a[@]}"
echo "keys ${!a[*]}"
echo "vals ${a[*]}"
a+=(t)
echo "last idx ${!a[@]: -1}"
for i in "${!a[@]}"; do printf '%s:%s ' "$i" "${a[i]}"; done; echo
