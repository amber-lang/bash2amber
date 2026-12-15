#!/bin/bash
a=(p q r s)
unset 'a[1]'
a+=(t)
echo "${a[*]}"
for i in "${!a[@]}"; do echo "$i:${a[i]}"; done
