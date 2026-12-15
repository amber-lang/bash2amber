#!/bin/bash
arr=('$x' '{a,b}' 'back\slash' '"dq"' '*' 'sp ace')
for item in "${arr[@]}"; do
  echo "[$item]"
done
echo "${#arr[2]} ${arr[4]}"
