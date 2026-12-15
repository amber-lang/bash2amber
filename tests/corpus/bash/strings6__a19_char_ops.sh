#!/bin/bash
s="Hello"
for (( i=0; i<${#s}; i++ )); do
  printf '%s:%d ' "${s:i:1}" "'${s:i:1}"
done
echo
first=${s:0:1}; last=${s: -1}
echo "$first$last ${s:1:-1} ${s::2}"
rev=""
for (( i=${#s}-1; i>=0; i-- )); do rev+=${s:i:1}; done
echo "$rev"
