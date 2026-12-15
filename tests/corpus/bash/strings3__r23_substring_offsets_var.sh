#!/bin/bash
s="0123456789"
for i in 0 4 8; do
  echo "${s:i:2}"
done
len=3
echo "${s: -len}"
echo "${s:2:len}"
