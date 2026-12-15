#!/bin/bash
total=0
printf '1\n2\n3\n' | while read -r v; do total=$((total+v)); done
echo "total=$total"
(( total == 0 )) && echo "zero"
