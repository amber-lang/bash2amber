#!/bin/bash
rec="name:Ann Lee:42::x"
IFS=: read -r f1 f2 f3 f4 f5 <<< "$rec"
echo "[$f1][$f2][$f3][$f4][$f5]"
f2="changed $f2"
echo "[$f2] ${f2#changed }"
