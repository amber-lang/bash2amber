#!/bin/bash
arr=(x y)
cat <<EOF2
items: ${arr[*]}
first: ${arr[0]}
count: ${#arr[@]}
EOF2
