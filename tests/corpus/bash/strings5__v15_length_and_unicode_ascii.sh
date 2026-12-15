#!/bin/bash
s="tab	and \"q\""
echo ${#s}
n=${#s}
echo "n=$n last=${s:n-1}"
e=""
echo "${#e} [${e:0:3}]"
