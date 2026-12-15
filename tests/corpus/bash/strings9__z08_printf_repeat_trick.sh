#!/bin/bash
n=5
line=$(printf '%.0s=' $(seq 1 $n))
echo "$line"
printf '%*s\n' 3 '' | tr ' ' '*'
