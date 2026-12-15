#!/bin/bash
names=(alpha beta gamma)
echo "${names[@]/#/--}"
echo "${names[@]/%/.txt}"
opts=("${names[@]/#/--with-}")
printf '%s\n' "${opts[@]}"
merged=("${names[@]:0:2}" "${opts[@]: -1}")
echo "${merged[*]}"
