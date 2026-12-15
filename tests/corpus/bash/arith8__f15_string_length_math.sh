#!/bin/bash
s="abcdefg"
n=$(( ${#s} * 2 ))
echo "$n"
m=$(expr ${#s} - 3)
echo "$m"
if [ ${#s} -gt 5 ] && (( ${#s} % 2 == 1 )); then
  echo "odd long"
fi
